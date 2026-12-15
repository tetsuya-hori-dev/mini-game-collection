package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.BlackjackSession;
import model.User;

/**
 * Servlet implementation class BlackjackServlet
 */
@WebServlet("/BlackjackServlet")
public class BlackjackServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	/**
	 ページの読み込み、リフレッシュ、リダイレクトによるアクセス時に動作する
	 セッションから現在のゲーム状況を読み取り、表示するJSP画面を決める
	 */
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		//セッションオブジェクトの取得
		HttpSession session = request.getSession();
		//ユーザー情報を取得
		User loginUser = (User) session.getAttribute("loginUser");
		//ログインチェック
		if (loginUser == null) {
			//ログインセッションがない場合はログイン画面へ
			response.sendRedirect("LoginServlet"); 
			return;
		}
		//ゲームの初期化
		String menu = request.getParameter("menu");
		//menu=trueの時
		if ("true".equals(menu)) {
			//セッションのデータを破棄し、新しいゲームを始める
			session.removeAttribute("BlackjackSession");
		}
	    //セッションから現在のゲーム状況を取得
		BlackjackSession blackjack = (BlackjackSession) session.getAttribute("BlackjackSession");
		
		//ゲームの状況に応じた画面遷移の振り分け
		//ゲームが開始されてない時
		if (blackjack == null) {
			//初期設定をするmenu画面を表示
			request.getRequestDispatcher("/WEB-INF/jsp/blackjack_menu.jsp").forward(request, response);
		//全ラウンド終了またはゲームが終了した時
		} else if (blackjack.isGameOver()) { 
			//最終敵なチップの獲得ランキングを表示するresult画面を表示
			request.getRequestDispatcher("/WEB-INF/jsp/blackjack_result.jsp").forward(request, response);
		} else {
			//ゲーム進行中自分がバースト(脱落)していても、全ラウンドが終わるまではこちらの通常画面を表示
			request.getRequestDispatcher("/WEB-INF/jsp/blackjack.jsp").forward(request, response);
		}	
	}
	/**
	  画面のボタンやフォーム送信によって動作する
	  モデルのロジックを呼び出してデータを書き換えた後、F5キーによる二重送信（リロードバグ）を防ぐため、
	  すべての処理の最後で「BlackjackServlet（doGet）」へリダイレクトします。
	 **/
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		//セッションオブジェクトの取得
		HttpSession session = request.getSession();
		//ログインユーザーの取得
		User loginUser = (User) session.getAttribute("loginUser");
		//ログインチェック
		if (loginUser == null) {
			response.sendRedirect("LoginServlet");
			return;
		}
		
		//セッションから現在のゲームオブジェクトを取り出す
		BlackjackSession blackjack = (BlackjackSession) session.getAttribute("BlackjackSession");
		//画面から起きられてきたアクションパラメーターを判定
		String action = request.getParameter("action");
		//ゲームスタート
		if ("start".equals(action)) {
			//プレイ人数とラウンド数を取得
			int userCount = Integer.parseInt(request.getParameter("userCount"));
			int maxRounds = Integer.parseInt(request.getParameter("maxRounds"));
			//新しいブラックジャックセッションを構築
			blackjack = new BlackjackSession(userCount, maxRounds);
			session.setAttribute("BlackjackSession", blackjack);
		//オブジェクトが既にある時
		} else if (blackjack != null) {
			//ベットのアクション
			if ("bet".equals(action)) {
				//送られてきたベット額を配列で取得
				String[] betAmounts = request.getParameterValues("betAmount");
				int userCount = blackjack.getUserCount();
				//ユーザーの順番に処理を実行
				for (int i = 0; i < userCount; i++) {
					//amountにベット額を代入
					int amount = Integer.parseInt(betAmounts[i]);
					blackjack.bet(i, amount);
				}
				//全員のベット完了後、最初のカードを配る
				blackjack.dealInittalCards();
			//ヒットのアクション
			} else if ("hit".equals(action)) {
				//手番のユーザーの手札にカードを１枚追加する
				//手札が21を超えたら自動的にスタンドを呼び出す
				blackjack.hit(); 
			//スタンドのアクション
			} else if ("stand".equals(action)) {
				//手番のユーザーの番を終了し次の人の番に進める
				blackjack.stand();
			//ネクストのアクション
			} else if ("next".equals(action)) {
				//次のラウンドへ進む処理
				//最大ラウンド数に達するか、１人以外破産下場合は終了する
				blackjack.nextRound(); 
			} else if ("cpuDraw".equals(action)) {
				// ディーラーに1枚引かせ、終了フラグを取得
				boolean isFinished = blackjack.drawCardForCPU();
				
				// Ajaxに対して、終了したかどうかの結果をテキストで返す
				response.setContentType("text/plain");
				response.setCharacterEncoding("UTF-8");
				response.getWriter().write(String.valueOf(isFinished));
				return; // リダイレクトせずにここで終了
			} else if("giveup".equals(action)) {
				response.sendRedirect(request.getContextPath() + "/MainServlet");
				return;
			}
		}
		//処理終了後自身のGETリクエストへリダイレクト
		response.sendRedirect("BlackjackServlet");
	}
}