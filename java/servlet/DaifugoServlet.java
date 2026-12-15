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

import model.Daifugo;
import model.DaifugoCpuPlayer;
import model.HumanPlayer;
import model.Player;
import model.TrumpCard;
import model.User;

/**
 * Servlet implementation class LoginServlet
 */
@WebServlet("/DaifugoServlet")
public class DaifugoServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	/**
	 * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse response)
	 */
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		//★追加（9･16）　セッションからログインユーザーを確認
		HttpSession session = request.getSession();
		User loginUser = (User) session.getAttribute("loginUser");
		
		//ログインしていなければログイン画面へリダイレクト
		if(loginUser == null) {
			response.sendRedirect("LoginServlet");
			return;
		}
		
		session.removeAttribute("game");
		request.getRequestDispatcher("/WEB-INF/jsp/daifugo.jsp").forward(request, response);
	}

	/**
	 * @see HttpServlet#doPost(HttpServletRequest request, HttpServletResponse response)
	 */
 
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		request.setCharacterEncoding("UTF-8");
		//JSPからactionを受け取る
		String action = request.getParameter("action");
		HttpSession session = request.getSession();
		
		User loginUser = (User)session.getAttribute("loginUser");
		
		if(loginUser == null) {
			response.sendRedirect("/WEB-INF/jsp/index.jsp");
			return;
		}
		
		//ログインユーザーの名前を取得
		String myName = (loginUser != null) ? loginUser.getUserName() : "あなた";
		
		
		//actionがstartかrestartだったら、初期化処理
		if ("start".equals(action) || "restart".equals(action)) {
			int pCount = 4; // デフォルトは4人
			
			if ("start".equals(action)) {
				// 新規スタート時,JSPのボタンから送られてきた人数を受け取る
				String countStr = request.getParameter("playerCount");
				if (countStr != null && !countStr.isEmpty()) {
					pCount = Integer.parseInt(countStr);
				}
				// 次のゲームに引き継げるように、選んだ人数をセッションに記憶しておく
				session.setAttribute("chosenPlayerCount", pCount);
			} else if ("restart".equals(action)) {
				// 2戦目以降のリスタート時,セッションに記憶しておいた前回の人数を引き継ぐ
				Integer savedCount = (Integer) session.getAttribute("chosenPlayerCount");
				if (savedCount != null) {
					pCount = savedCount;
				}
			}
			
			// initGame メソッドに、決定した人数（pCount）を添えて呼び出す
			initGame(session, pCount);
		}
		
		//sessionから現在進行中のデータを取り出す
		Daifugo game = (Daifugo)session.getAttribute("game");
		 // もしセッションにデータがなければ、まだゲームが始まっていない
	    if (game == null) {
	        // 初期画面に戻す、あるいはここで自動初期化
	        response.sendRedirect("/WEB-INF/jsp/daifugo.jsp"); 
	        return;
	    }

		if("submit".equals(action)) {
			//画面から届いたカードの番号リストを基に、スートと番号のリストに変換
			List<TrumpCard> selectedCards = getSelectedCardsFromRequest(request, game);
			// セッションから現在のプレイヤーオブジェクトを取り出す
			HumanPlayer currentPlayer = (HumanPlayer) session.getAttribute("currentPlayer");
					
			// HumanPlayerにカードを出すようにターン処理を行わせる
			boolean isSuccess = currentPlayer.playerTurn(game, selectedCards);
			
			// もしルール違反でカードが出せなかったら
			if (!isSuccess) {
				request.setAttribute("errorMessage", "そのカードは出せません！");
				// 画面にエラーの文字を表示したいので、Redirectではなくフォワードする
				request.getRequestDispatcher("/WEB-INF/jsp/daifugo.jsp").forward(request, response);
				return; // 処理終了
			}
			
			// 自分があがったとき、他のプレイヤーの手番をwhileで回す
			if (game.getRankings().contains(myName)) {
				System.out.println(myName + "が上がったため、残りのCPUバトルを高速シミュレーションします。");
				
				int loopCount = 0; // 無限ループストッパー
				
				// まだあがっていないプレイヤーが1人以下になるまでループを回す
				while (game.getRankings().size() < game.getPlayers().size() - 1 && loopCount < 1000) {
					loopCount++;
					
					// 手番の名前をここで新しく取得
					String currentCpuName = game.getCurrentTurnUser();
					
					//ゾンビ場札を完全消去
					if (currentCpuName != null && !currentCpuName.isEmpty()) {
						if (game.getPassFlags().get(currentCpuName) != null && game.getPassFlags().get(currentCpuName)) {
							if (game.getFieldCards() != null) {
								game.getFieldCards().clear(); 
							}
						}
					}
					
					//手番のプレイヤーが null、空文字、あなた、すでに上がっている人なら、手番を次に進めてスキップ
					if (currentCpuName == null || currentCpuName.isEmpty() || game.getRankings().contains(currentCpuName) || myName.equals(currentCpuName)) {
						game.moveNextPlayer();
						continue; // 手番を進めたので、次のループの判定へスキップ
					}
					
					DaifugoCpuPlayer currentCpu = null;
					// 現在の手番のCPUオブジェクトを探す
					for (Player p : game.getPlayers()) {
						if (p.getName().equals(currentCpuName) && p instanceof DaifugoCpuPlayer) {
							currentCpu = (DaifugoCpuPlayer) p;
							break;
						}
					}

					if (currentCpu != null) {
						// 2秒待たずに、メソッドをその場で直接実行してCPUを動かす
						currentCpu.cpuTurn(game); 
					} else {
						// 万が一番のユーザーがスタックした際のエスケープ用の安全装置
						game.moveNextPlayer();
					}
				}

				// バトルが終了した時点で、まだ rankings に入っていない最後の1人をrankings に追加
				if (game.getRankings().size() == game.getPlayers().size() - 1) {
					for (Player p : game.getPlayers()) {
						if (!game.getRankings().contains(p.getName())) {
							game.getRankings().add(p.getName()); 
							break;
						}
					}
				}
				System.out.println("🏆 全員の順位が決定しました！最終ランキング: " + game.getRankings());
			} 
		}
		// actionがパスだった場合
				else if("pass".equals(action)) {
					String userName = request.getParameter("userName");
					// 自分の番じゃないのに通信が走った場合は、passTurnを動かさずに無視する
					if (game.getCurrentTurnUser().equals(userName)) {
						boolean isPassSuccess = game.passTurn(userName); // パスを実行
						
						// 場にカードが出ていない時のパス失敗エラー
						if (!isPassSuccess) {
							request.setAttribute("errorMessage", "場にカードが出ていない時はパスできません！");
							request.getRequestDispatcher("/WEB-INF/jsp/daifugo.jsp").forward(request, response);
							return;
						}
					} else {
						System.out.println("⚠️【システム警告】手番ではないプレイヤーからのリクエストをブロックしました: " + userName);
					}
				}
		// JavaScriptの2秒タイマーから「cpu_run」が届いた時の処理
				else if ("cpu_run".equals(action)) {
					String currentCpuName = game.getCurrentTurnUser();
					
					if(currentCpuName == null || currentCpuName.isEmpty()|| game.getRankings().contains(currentCpuName)) {
						System.out.println("【警告】すでに上がっている" + currentCpuName + "に手番が回っているためスキップします");
						game.moveNextPlayer();
					}else {
						DaifugoCpuPlayer currentCpu = null;
				// 現在の手番のCPUオブジェクトを1人だけ探す
				for (Player p : game.getPlayers()) {
					if (p.getName().equals(currentCpuName) && p instanceof DaifugoCpuPlayer) {
						currentCpu = (DaifugoCpuPlayer) p;
						break;
					}
				}
			// CPUを実際に1手動かすための処理
				if (currentCpu != null) {
							currentCpu.cpuTurn(game);
				} else {
				// 万が一手番がバグでスタックした際のエスケープ用の安全装置
					game.moveNextPlayer();
					}
				}
		}
		//actionがパスだった場合
		else if("pass".equals(action)) {
			String userName = request.getParameter("userName");
		// 自分の番じゃないのに通信が走った場合は、passTurnを動かさずに無視する
				if (game.getCurrentTurnUser().equals(userName)) {
					game.passTurn(userName); // パスを実行して次の人へ
				} else {
					System.out.println("⚠️【システム警告】手番ではないプレイヤーからのリクエストをブロック: " + userName);
				}
		}

		session.setAttribute("game", game); 
		//処理が終わったら、最新の大富豪画面を表示
		request.getRequestDispatcher("/WEB-INF/jsp/daifugo.jsp").forward(request, response);
		}

	private List<TrumpCard> getSelectedCardsFromRequest(HttpServletRequest request, Daifugo game) {
		//変換した本物のカードを入れて返すための、空のリストを用意
		List<TrumpCard> list = new ArrayList<>();
		//画面のselectedCardIndexesで選ばれた数字を文字列の配列として受け取る
		String[] indexes = request.getParameterValues("selectedCardIndexes");
		
		//選んだカードがnullでなければ
		if(indexes != null) {
			//プレイヤーの手札を処理
			String userName = request.getParameter("userName");
			//手札を取得
			List<TrumpCard> hand = game.getHands().get(userName);
			for(String indexStr : indexes) {
				int index = Integer.parseInt(indexStr);
				if (index >= 0 && index < hand.size()) {
					list.add(hand.get(index));
				}
			}
		}
		return list;
	}

	//新しく大富豪を開始する
	private void initGame(HttpSession session, int pCount) {
		//セッションからログインユーザーを取得
		User loginUser = (User) session.getAttribute("loginUser");
		String myName = (loginUser != null) ? loginUser.getUserName() : "あなた";
		
		//参加プレイヤーを全員格納するための空のリストを用意
		List<Player> players = new ArrayList<>();
		
		HumanPlayer user = new HumanPlayer("1", myName);
		//用意したリストに参加者を追加(CPUはひとまずHumanPlayerで代用)
		players.add(user);
		players.add(new DaifugoCpuPlayer("2", "ハリー",1)); 
		players.add(new DaifugoCpuPlayer("3", "ロン",2)); 
		players.add(new DaifugoCpuPlayer("4", "ハーマイオニー",3));
		// もしJSPで「5人で遊ぶ」ボタンが押されていたら、5人目のCPUを追加
		if (pCount == 5) {
			players.add(new DaifugoCpuPlayer("5", "ヴォルデモート", 3));
		}		
		//大富豪のゲームオブジェクトを作成する
		//コンストラクタが動き、プレイヤー順のランダムシャッフルと全員へのカード配布が実行
		Daifugo game = new Daifugo(players, 1);
		//生成したゲームのデータ全てをセッションに"game"で保存
		session.setAttribute("game", game);
		//doPostでcurrentPlayserとして取り出せるように、userも一緒に保存
		session.setAttribute("currentPlayer", user);
		//ゲームを始める前に前回のセッションのデータをクリアする
		session.setAttribute("prev_isLock", false);
	    session.setAttribute("prev_isRevolution", false);
	    session.removeAttribute("notified_winners"); 
	}
}
