package servlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.GameResult;
import model.GameType;
import model.HumanPlayer;
import model.Player;
import model.UnoCpuPlayer;
import model.UnoSession;
import model.User;

@WebServlet("/UnoServlet")
public class UnoServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User loginUser = (User) session.getAttribute("loginUser");

        if (loginUser == null) {
            response.sendRedirect("LoginServlet");
            return;
        }

        String action = request.getParameter("action");
        
        //ルール画面を表示する
        if("rule".equals(action)) {
        	request.getRequestDispatcher("/WEB-INF/jsp/rule.jsp").forward(request,response);
        	return;
        }

        // トップ画面へ戻る
        if ("top".equals(action)) {
            session.removeAttribute("currentUnoSession");
            session.removeAttribute("gameResult");
            session.removeAttribute("savedPlayerCount"); 
            session.removeAttribute("showRuleOnStart"); 
            request.getRequestDispatcher("/WEB-INF/jsp/main.jsp").forward(request, response);
            return;
        }
        //サーブレットが最初に呼ばれた時
        if(action == null || action.equals("")) {
        	Boolean hasSeen = (Boolean) session.getAttribute("hasSeenRules");
        	if(Boolean.TRUE.equals(hasSeen)){
        	    session.setAttribute("showRuleOnStart",false);
        	}else {
        		session.setAttribute("showRuleOnStart", true);
        	}
        }
        
     // もう一度PLAY → スタート画面へ
        if ("restart".equals(action)) {
            session.removeAttribute("currentUnoSession");
            session.removeAttribute("gameResult");
            session.removeAttribute("savedPlayerCount");
            session.setAttribute("showRuleOnStart",false);
            session.setAttribute("hasSeenRules",true);

            request.getRequestDispatcher("/WEB-INF/jsp/uno.jsp").forward(request, response);
            return;
        }
        
     // 新しいゲームの開始
        if ("start".equals(action)) {
            session.removeAttribute("gameResult");
            
            //リクエストから人数を取得
            String countParam = request.getParameter("playerCount");
            
            //もう一度PLAYなど、人数がまだ選択されていない場合
            if (countParam == null || countParam.isEmpty()) {
            	
            	//現在のゲームをクリア
            	session.removeAttribute("currentUnoSession");
            	
            	//前回の人数もクリア
            	session.removeAttribute("savedPlayerCount");
            	
            	//人数選択画面を表示
            	request.getRequestDispatcher("/WEB-INF/jsp/uno.jsp").forward(request, response);
            	return;
            }
            
            List<Player> players = new ArrayList<>();
            String myName = loginUser.getUserName();

            players.add(new HumanPlayer(myName, myName));
            
            //リクエストから人数を取得（デフォルトは４人）
            int totalPlayers = 4;
            
            try {
                if (countParam != null && !countParam.isEmpty()) {
                    // リクエストパラメータがあれば優先
                    totalPlayers = Integer.parseInt(countParam);
                } else {
                    // リクエストパラメータがない場合のみセッションから前回の値を取得
                    Integer existingSavedCount = (Integer) session.getAttribute("savedPlayerCount");
                    if (existingSavedCount != null) {
                        totalPlayers = existingSavedCount;
                    }
                }
                
                //2～5人の範囲に収めるバリデーション
                if (totalPlayers < 2) totalPlayers = 2;
                if (totalPlayers > 5) totalPlayers = 5;
                
                //選ばれた人数をセッションに保存する
                session.setAttribute("savedPlayerCount", totalPlayers);
            } catch(NumberFormatException e) {
                totalPlayers = 4;
            }
            
            //CPUのアイコン/名前の候補リスト
            String[] cpuNames = {"ウサギ🐰","タヌキ🦝","ネコ🐱","イヌ🐶"};
            
            //参加人数に合わせてCPUを動的追加（playerを引いた人数分）
            int cpuCount = totalPlayers -1;
            for (int i = 1; i <= cpuCount; i++) {
                String avatar = (i <= cpuNames.length) ? cpuNames[i-1]:("cpu" + i);
                players.add(new UnoCpuPlayer("CPU" + i,avatar));
            }

            UnoSession uno = new UnoSession();
            uno.prepareGame(players);
            session.setAttribute("currentUnoSession", uno);
            
            session.setAttribute("showRuleOnStart", false);
            
            setJspAttributes(request, uno, loginUser);
            request.getRequestDispatcher("/WEB-INF/jsp/uno.jsp").forward(request, response);
            return;
        }

        UnoSession uno = (UnoSession) session.getAttribute("currentUnoSession");

     // リクエストに応じてCPUのターンを1ステップずつ進める
        if (uno != null && !uno.isGameOver()) {
            Player currentP = uno.getCurrentPlayer();
            if ("cpuStep".equals(action) && currentP != null && currentP instanceof UnoCpuPlayer && !uno.isWaitingForColorSelection()) {
                synchronized (uno) {
                    uno.processCpuTurnStep();
                }
                session.setAttribute("currentUnoSession", uno);
            }
        }

        // ゲーム終了時のデータ保存（条件を満たしていればランキングや勝敗データを保存）
        if (uno != null && uno.isGameOver()) {
            saveGameResultIfNeeded(session, uno);
        }

        // JSPへ渡す変数を一括設定し、フォワード
        setJspAttributes(request, uno, loginUser);
        request.getRequestDispatcher("/WEB-INF/jsp/uno.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
    	request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        User loginUser = (User) session.getAttribute("loginUser");
        session.setAttribute("hasSeenRules", true);        
        
        //未ログインの場合はログイン画面へリダイレクト
        if (loginUser == null) {
            response.sendRedirect("LoginServlet");
            return;
        }
        
        //ゲームセッションを取得し、存在しない場合は新規ゲーム開始へ誘導
        UnoSession uno = (UnoSession) session.getAttribute("currentUnoSession");
        if (uno == null) {
            response.sendRedirect("UnoServlet?action=start");
            return;
        }
        String action = request.getParameter("action");
        String myName = loginUser.getUserName();
        
        //競合を防ぐ同期ブロック内でアクションを処理
        synchronized (uno) {
            if ("play".equals(action)) {
            	//手札からカードを出す処理
                String choiceCardParam = request.getParameter("choiceCard");
                if (choiceCardParam != null) {
                    try {
                        int choiceCard = Integer.parseInt(choiceCardParam);
                        uno.playCard(myName, choiceCard);
                    } catch (NumberFormatException e) {
                        System.out.println("UNO: choiceCardが不正です");
                    }
                }
              //山札からカードを引く処理
            } else if ("draw".equals(action)) {
                uno.drawCard(myName);
              //ワイルドカード使用時の色選択処理
            } else if ("chooseColor".equals(action)) {
                uno.handleWildCard(request.getParameter("chooseColor"));
              //UNO宣言の処理
            } else if ("unoCall".equals(action)) {
                if (uno.getUserHandSize(myName) == 1) {
                    uno.declareUno(myName);
                }
                //ターンパスの処理
            } else if ("pass".equals(action)) {
                uno.passTurn(myName);
            }
            //ゲーム終了時は結果を保存
            if (uno.isGameOver()) {
                saveGameResultIfNeeded(session, uno);
            }
            //更新したセッション情報を保存
            session.setAttribute("currentUnoSession", uno);
        }
        //二重送信防止(PRGパターン）のため自身へリダイレクト
        response.sendRedirect("UnoServlet");
    }

    // JSPの描画に必要な各種ステータスをリクエストスコープにセットするヘルパー
    private void setJspAttributes(HttpServletRequest request, UnoSession uno, User loginUser) {
        if (uno != null && loginUser != null) {
            String myName = loginUser.getUserName();
            request.setAttribute("currentMyHandSize", uno.getUserHandSize(myName));
            request.setAttribute("isUnoWaiting", uno.isUnoWaiting());
            request.setAttribute("isGameOver", uno.isGameOver());
            request.setAttribute("rankingList", uno.getRanking());
            
            request.setAttribute("unoSession", uno);
            request.setAttribute("showColorPicker", uno.isWaitingForColorSelection());
            request.setAttribute("isMyTurn", uno.getCurrentPlayer() != null && uno.getCurrentPlayer().getName().equals(myName));
       
            request.setAttribute("actionEffect", uno.getLastActionEffect());
            uno.clearLastActionEffect();
                        
            
            Player currentP = uno.getCurrentPlayer();
            request.setAttribute("isCpuTurn", (currentP != null && currentP instanceof UnoCpuPlayer));
            boolean isPlaying = !uno.isGameOver(); 
            request.setAttribute("isPlaying", isPlaying);
        } else {
        	//セッションが存在しない場合の初期値
            request.setAttribute("currentMyHandSize", 0);
            request.setAttribute("isUnoWaiting", false);
            request.setAttribute("isGameOver", false);
            request.setAttribute("rankingList", new ArrayList<>());
            request.setAttribute("isCpuTurn", false);
            request.setAttribute("isPlaying", false);
        }
    }

    // ゲーム結果の保存処理（ゲームが終了しており、かつ結果が未保存の場合にのみ順位データを保存するヘルパー）
    private void saveGameResultIfNeeded(HttpSession session, UnoSession uno) {
        if (uno == null || !uno.isGameOver() || session.getAttribute("gameResult") != null) {
            return;
        }

        java.util.Map<String, Integer> rankingsMap = new java.util.HashMap<>();
        List<String> rankingList = uno.getRanking();
        
        //ランキングリストを順位付きのマップに変換
        if (rankingList != null) {
            for (int i = 0; i < rankingList.size(); i++) {
                rankingsMap.put(rankingList.get(i), i + 1);
            }
        }
       
        //ゲーム結果オブジェクトを生成してセッションに格納
        GameResult gameResult = new GameResult(
            session.getId(), GameType.Uno, rankingsMap, new java.util.HashMap<>()
        );
        session.setAttribute("gameResult", gameResult);
    }
}