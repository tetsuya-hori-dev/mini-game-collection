package servlet;

import java.io.IOException;
import java.util.List;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.SolitaireDAO;
import model.SolitaireSession;
import model.SolitaireTime;
import model.User;

@WebServlet("/SolitaireServlet")
public class SolitaireServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
	    // セッションからユーザー情報を取得
	    HttpSession session = request.getSession();
	    User loginUser = (User) session.getAttribute("loginUser");
	    
	    // ログインチェック
	    if (loginUser == null) {
	        response.sendRedirect("LoginServlet"); 
	        return;
	    }
	    
	    //メイン画面から戻ってきた（URLに?menu=trueがある）場合、前回のゲーム状態を完全に消去する
	    String menu = request.getParameter("menu");
	    if ("true".equals(menu)) {
	        session.removeAttribute("solitaireSession");
	        response.sendRedirect("MainServlet");
	        return; 
	    }
	    
	    int userId = loginUser.getUserId();
	    String gameId = "solitaire";
	    SolitaireDAO dao = new SolitaireDAO();
	    
	    // セッションから現在のゲーム状態（SolitaireSession）を取り出す
	    // ※上の処理で消去されていれば、ここではnullになります
	    SolitaireSession solitaire = (SolitaireSession) session.getAttribute("solitaireSession");
	    
	    // 【分岐1】まだゲームが始まっていない場合（solitaire が null の場合）➔ メニュー画面を表示
	    if (solitaire == null) {
	        // ベストタイムとランキングを取得してリクエストスコープにセット
	        double bestTime = dao.getBestTime(userId, gameId);
	        List<SolitaireTime> rankingList = dao.getRanking(gameId, 5);
	        
	        request.setAttribute("bestTime", bestTime);
	        request.setAttribute("rankingList", rankingList);		
	        
	        // メニュー画面へフォワード
	        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/jsp/solitaire_menu.jsp");
	        dispatcher.forward(request, response);
	    } 
	    // 【分岐2】すでにゲームが始まっている場合 ➔ ゲーム画面を表示
	    else {
	        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/jsp/solitaire.jsp");
	        dispatcher.forward(request, response);
	    }
	}
	
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		HttpSession session = request.getSession();
		User loginUser = (User) session.getAttribute("loginUser");
		
		// ログインチェック
		if (loginUser == null) {
			response.sendRedirect("LoginServlet");
			return;
		}
		
		// セッションから solitaireSession を取り出す
	    SolitaireSession solitaire = (SolitaireSession) session.getAttribute("solitaireSession");
		// メニュー画面やゲーム画面から送られてきた "action" パラメータを受け取る
		String action = request.getParameter("action");
		
		// 【処理A】「ゲームスタート」または「リセット」ボタンが押された場合
		if ("start".equals(action) || "reset".equals(action)) {
			String userIdStr = String.valueOf(loginUser.getUserId());
			// 新しいゲームセッション（カードのシャッフルや初期配置）を作成してセッションに保存
			solitaire = new SolitaireSession(userIdStr);
			session.setAttribute("solitaireSession", solitaire);
			// 新規スタート時はここで処理を終えて画面を更新
			response.sendRedirect("SolitaireServlet");
			return;
		}
		
		// 【処理B】ゲーム中の各種操作（カード移動や山札めくりなど）を実行する
	    if (solitaire != null) {
	        if ("drawStock".equals(action)) {
	            // 山札をめくる、または山札を補充する
	            solitaire.drawStock(); 
	        } else if ("giveUp".equals(action)) {
	            // ギブアップ時はゲームセッションを削除する
	            session.removeAttribute("solitaireSession");
	        } else if ("moveCard".equals(action)) {
	            String fromColStr = request.getParameter("fromCol");
	            String fromIndexStr = request.getParameter("fromIndex");
	            String targetIndexStr = request.getParameter("targetIndex");
	            String targetType = request.getParameter("targetType");

	            // ★安全ガード：パラメータが null または空文字の場合は、解析せずに安全にリダイレクトして終わる
	            if (fromColStr == null || fromColStr.isEmpty() || "undefined".equals(fromColStr) ||
	            	fromIndexStr == null || fromIndexStr.isEmpty() || "undefined".equals(fromIndexStr) ||
	            	targetIndexStr == null || targetIndexStr.isEmpty() || "undefined".equals(targetIndexStr)) {
	            	    
	            	// 不正な通信は無視して、安全に画面をリロードして終了
	            	response.sendRedirect("SolitaireServlet");
	            	return;
	            }
	            
	            int fromCol = Integer.parseInt(fromColStr);
	            int fromIndex = Integer.parseInt(fromIndexStr);
	            int targetIndex = Integer.parseInt(targetIndexStr);  
	            // モデルに移動処理を依頼する
	            solitaire.moveCard(fromCol, fromIndex, targetType, targetIndex);
	        } else if("moveWaste".equals(action)) {
	            // 捨て札からの移動処理
	        	String targetType = request.getParameter("targetType");
	        	int targetIndex = Integer.parseInt(request.getParameter("targetIndex"));
	        	
	        	if ("tableau".equals(targetType)) {
	        		// 捨て札から場札へ移動
	        		solitaire.moveWasteToTableau(targetIndex);
	        	} else if ("foundation".equals(targetType)) {
	        		// 捨て札から組札へ移動
	        		solitaire.moveWasteToFoundation();
	        	}
	        } else if ("moveFoundation".equals(action)) {
	            // JSから送られてきたマーク名("CLUB"など)と、移動先の場札の列番号を取得
	            String fromSuit = request.getParameter("formSuit"); // JS側のスペル(formSuit)に合わせます
	            String targetIndexStr = request.getParameter("targetIndex");
	            String targetType = request.getParameter("targetType");
	            
	            // 安全ガード：データが正しく届いている場合のみモデルを呼び出す
	            if (fromSuit != null && !fromSuit.isEmpty() && targetIndexStr != null && !"undefined".equals(targetIndexStr)) {
	                int targetIndex = Integer.parseInt(targetIndexStr);
	                
	                // 移動先が「場札（tableau）」であることを最終確認して、モデルのメソッドを実行！
	                if ("tableau".equals(targetType)) {
	                    solitaire.moveFoundationuToTableau(fromSuit, targetIndex);
	                }
	            }
	        }
	    }
		
		// 【処理C】すべての操作が終わったあとに、ゲームクリア判定とタイム保存を行う
	    if (solitaire != null && solitaire.isGameClear()) {
            System.out.println("=== GAME CLEAR DETECTED IN SERVLET ===");
            
            // 1. クリアタイムを確定させて取得する
            double clearTimeSeconds = solitaire.getClearTime();
            String gameId = "solitaire";		
            
            // 2. DAOを使ってデータベースにベストタイムを保存する
            SolitaireDAO dao = new SolitaireDAO();
            dao.saveBestTime(loginUser.getUserId(), gameId, clearTimeSeconds);
            
            // 3. クリア状態になった solitaire オブジェクトをセッションに上書き保存する
            session.setAttribute("solitaireSession", solitaire);
        }
		
		// すべての処理が終わったら doGet にリダイレクトして画面を更新する
		response.sendRedirect("SolitaireServlet");
	}
}