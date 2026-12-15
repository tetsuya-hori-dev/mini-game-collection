package model;

import java.util.ArrayList;
import java.util.List;

public class BlackjackSession implements Session {
	private List<TrumpCard> 	  stockPile;		 //山札の変数
	private List<List<TrumpCard>> userCard;			 //ユーザーの手札
	private List<TrumpCard> 	  CPUCard;			 //CPUの手札
	private int					  currentUserIndex;  //ユーザーのターン管理
	private int					  userCount;		 //ユーザーの人数
	private List<Integer> 		  userChips;		 //ユーザーの所持チップ
	private List<Integer> 		  userBets;			 //ユーザーのベット額
	private int 				  currentRound;		 //ラウンド数
	private int 				  maxRounds;		 //最大ラウンド数
	private boolean				  isGameOver = false;//ゲーム終了フラグ
	
	public boolean 				 isGameOver() 			{ return this.isGameOver; }
	public List<List<TrumpCard>> getUserCard()  		{ return this.userCard;}
	public List<TrumpCard> 		 getCPUCard()    		{ return this.CPUCard;}
	public int					 getCurrentUserIndex()  { return this.currentUserIndex;}
	public int					 getUserCount() 		{ return this.userCount;}
	public List<Integer>		 getUserChips()  		{ return this.userChips;}
	public List<Integer>		 getUserBets()  		{ return this.userBets;}
	public int		 			 getCurrentRound()  	{ return this.currentRound;}
	public int		 			 getMaxRounds()  		{ return this.maxRounds;}
	
	public void setStockPile(List<TrumpCard> stockPile) {
		this.stockPile = stockPile;
	}
	public void setUserCard(List<List<TrumpCard>> userCard) {
		this.userCard = userCard;
	}
	public void setUserChips(List<Integer> userChips) {
		this.userChips = userChips;
	}
	public void setUserBets(List<Integer> userBets) {
		this.userBets = userBets;
	}
	
	// コンストラクタ(初期化用)
	public BlackjackSession(int userCount, int maxRounds) {
		this.maxRounds = maxRounds;
		this.currentRound = 1;
		this.userCount = userCount;
		
		// ユーザーのチップのリストを作成
		this.userChips = new ArrayList<>();
		for (int i = 0; i < userCount; i++) {
			this.userChips.add(10000);
		}
		
		// ユーザーのベットリストを作成
		this.userBets = new ArrayList<>();
		for (int i = 0; i < userCount; i++) {
		    this.userBets.add(0);
		}
		
		// 山札を生成してシャッフル
		this.stockPile = TrumpCard.createStandardDeck();
		TrumpCard.shuffleDeck(this.stockPile);
	}
	
	// カードを引くメソッド
	@Override
	public TrumpCard drawCard() {
		//山札が空もしくはnullなら
		if (stockPile == null || stockPile.isEmpty()) {
			//新しい山札を生成
			this.stockPile = TrumpCard.createStandardDeck();
			//山札をシャッフルする
			TrumpCard.shuffleDeck(this.stockPile);
		}
		//山札の一番上からカードを１枚取得
		TrumpCard card = stockPile.remove(stockPile.size() - 1);
		//カードを表にする
		card.setState(true); // 表向き
		return card;
	}
	
	// これはブラックジャックではいらないメソッド
	@Override
	public TrumpCard getNowCard() {
		return null;
	}
	
	// チップをかけるメソッド（重複を解消し、安全な残高チェック付きの戻り値booleanに統一）
	public boolean bet(int userIndex, int betAmount) {
		if (userIndex < 0 || userIndex >= userCount) {
			return false;
		}
		//ユーザーごとにチップを管理
		int chips = userChips.get(userIndex);
		//ベット額に対してチップが足りるかチェック
		if (chips >= betAmount) {
			userChips.set(userIndex, chips - betAmount);
			userBets.set(userIndex, betAmount);
			return true;
		}
		return false;
	}
	
	//特定のプレイヤーが完全に破産（脱落）しているかチェックするメソッド
	public boolean isUserOut(int userIndex) {
		if (userIndex < 0 || userIndex >= userCount) {
			return true;
		}
		// 所持チップが0、かつ現在のベット額も0なら「脱落（Out）」とみなす
		return userChips.get(userIndex) <= 0 && userBets.get(userIndex) <= 0;
	}
	
	// カードを最初に配るメソッド
	public void dealInittalCards() {
		// 毎ラウンド新しい山札（52枚）でゲームを行うためにここでリセット
		this.stockPile = TrumpCard.createStandardDeck();
		TrumpCard.shuffleDeck(this.stockPile);

		// 手番をプレイヤー1（インデックス0）にリセット
		this.currentUserIndex = 0;

		// ユーザーの手札を人数分作成
		this.userCard = new ArrayList<>();
		for (int i = 0; i < userCount; i++) {
			this.userCard.add(new ArrayList<>());
		}
		
		// ユーザーにそれぞれ2枚ずつカードを配る
		for (int i = 0; i < userCount; i++) {
			for (int j = 0; j < 2; j++) {
				TrumpCard card = drawCard();
				this.userCard.get(i).add(card);
			}
		}
		
		// CPU（ディーラー）の手札を初期化
		this.CPUCard = new ArrayList<>();
		for (int i = 0; i < 2; i++) {
			TrumpCard card = drawCard();
			if (i == 1) {
				card.setState(false); // 2枚目は裏向き
			}
			this.CPUCard.add(card);
		}
		//ユーザーが破産していればスキップ
		while (currentUserIndex < userCount && isUserOut(currentUserIndex)) {
		    currentUserIndex += 1;
		}
	}
	
	// ユーザーがカードを引いた際にバーストしないかチェックするメソッド
	public void hit() {
		//ユーザーの手札を作成
		List<TrumpCard> hand = userCard.get(currentUserIndex);
		//カードを引く
		TrumpCard card = this.drawCard();
		//手札にカードを加える
		hand.add(card);
		
		// 手札の合計値が21を超えるとバーストし強制的にstandを呼び出す
		if (calculateScore(hand) > 21) {
			this.stand();
		}
	}

	// ユーザーがバーストするかターンを終了すると次のユーザーに交代するメソッド
	public void stand() {
		// ユーザーのターンを進める
		currentUserIndex += 1;
		// 次のターンのユーザーが破産している場合スキップする
		while (currentUserIndex < userCount && isUserOut(currentUserIndex)) {
			currentUserIndex += 1;
		}
		
		// 全てのユーザーのターンが終わったら、CPUのターン準備へ
		if (currentUserIndex == userCount) {
			// 伏せてあった2枚目のカードを表にする（まずは公開！）
			if (CPUCard != null && CPUCard.size() >= 2) {
				CPUCard.get(1).setState(true);
			}
			
			// もしプレイヤーが全員バーストしている場合は、ディーラーは引く必要がないので即終了処理へ
			boolean hasAliveUser = false;
			for (int i = 0; i < userCount; i++) {
				if (calculateScore(userCard.get(i)) <= 21 && !isUserOut(i)) {
					hasAliveUser = true;
					break;
				}
			}
			if (!hasAliveUser) {
				setlleRound();
			}
		}
	}
	
	// 手札の合計値の計算メソッド
	public int calculateScore(List<TrumpCard> hand) {
		if (hand == null) return 0;
		
		int count = 0;   // 手札の合計値
		int ACount = 0;  // 1（エース）の枚数
		
		for (int i = 0; i < hand.size(); i++) {
			//手札のカード毎に数字を取得しNに代入
			int N = hand.get(i).getNumber();
			if (N == 1) {
				count += 1;
				ACount += 1;
			} else if (N >= 11) {
				count += 10;
			} else {
				count += N;
			}
		}
		//Aが１枚でもありかつAを11としても合計値が21以下なら
		if (ACount > 0 && count + 10 <= 21) {
			//Aに10を加算する
			count += 10;
		}
		return count;
	}
	
	// 勝敗と配当を行うメソッド
	public void setlleRound() {
		for (int i = 0; i < userCount; i++) {
			//ユーザーごとのベット数を取得
			int bet = this.userBets.get(i);
			//ユーザーごとの手札を取得
			List<TrumpCard> hand = userCard.get(i);
			//ユーザーごとの手札の合計値を取得
			int userScore = calculateScore(hand);
			//ディーラーの手札の合計値を取得
			int CPUScore = calculateScore(CPUCard);
			
			//プレイヤー自身がすでにバーストしている場合は、ディーラーに関係なく没収（チップ処理はスキップ）
			if (userScore > 21) {
				continue;
			}
			
			boolean isUserBJ = (userScore == 21 && hand.size() == 2);
			boolean isCPUBJ = (CPUScore == 21 && CPUCard.size() == 2);
			
			// プレイヤーだけがナチュラルブラックジャック（3倍戻し、またはカジノルールの2.5倍戻し。ここでは現在のコードに合わせて3倍戻しにします）
			if (isUserBJ && !isCPUBJ) {
				this.userChips.set(i, this.userChips.get(i) + (bet * 3));
							
			// ディーラーだけがナチュラルブラックジャック（没収＝すでにベット時に引かれているので何もしない）
			} else if (!isUserBJ && isCPUBJ){
				// 何もしない
							
			// プレイヤーの勝ち（ディーラーがバースト、またはプレイヤーの方が点数が高い）
			} else if (CPUScore > 21 || CPUScore < userScore) {
				// ベットしたチップが2倍（賭け金100枚＋利益100枚＝200枚）になって戻る
				this.userChips.set(i, this.userChips.get(i) + (bet * 2));
							
			// 引き分け（賭けた分がそのまま手元に戻る 1倍戻し）
			} else if (userScore == CPUScore) {
				this.userChips.set(i, this.userChips.get(i) + bet);
			}
		}
	}
	
	// 生き残っている（バーストしていない）プレイヤーをチェックするメソッド
	private boolean hasAliveUser() {
		//ループで全てのユーザーを取得
		for (int i = 0; i < userCount; i++) {
			//合計点が21以下かつ破産していない
			if (calculateScore(userCard.get(i)) <= 21 && !isUserOut(i)) {
				//1人でも該当すればtrueを返す
				return true;
			}
		}
		return false;
	}
	
	/**
	 * ディーラーがカードを1枚引くメソッド（画面のタイマーなどから1秒ごとに呼ばれることを想定）
	 * @return CPUのターンが完全に終了した場合は true、まだ引き続ける場合は false
	 */
	public boolean drawCardForCPU() {
		int count = calculateScore(CPUCard);
		
		// プレイヤーが全員バーストしている、またはすでに17以上なら終了処理をしてtrueを返す
		boolean hasAliveUser = this.hasAliveUser();
		if (!hasAliveUser || count >= 17) {
			setlleRound();
			return true; 
		}

		// 1枚カードを引いて手札に加える
		TrumpCard card = this.drawCard();
		CPUCard.add(card);

		// 引いた後のスコアで再度判定
		count = calculateScore(CPUCard);
		if (count >= 17) {
			setlleRound();
			return true; // 17以上になったので終了
		}

		return false; // まだ17未満なので、次も引く必要がある
	}
	
	// ディーラーのターンが完全に終了（17以上、または全員バースト）しているか判定するメソッド
	public boolean isCPUTurnFinished() {
		//現在の手番のインデックスが参加人数未満なら
		// まだプレイヤーのターンは終了していない
		if (currentUserIndex < userCount) {
			return false;
		}
			
		// プレイヤーが全員バーストまたは破産しているかチェック
		boolean hasAliveUser = false;
		for (int i = 0; i < userCount; i++) {
			//手札が21以下で破産していないユーザーが1人でもいるかチェック
			if (calculateScore(userCard.get(i)) <= 21 && !isUserOut(i)) {
				hasAliveUser = true;//1人でもいればtureを代入
				break;//1人でもいれば終了
			}
		}
		// 全員バーストしているなら、ディーラーは引く必要がないので終了とみなす
		if (!hasAliveUser) {
			//trueを返して終了
			return true;
		}
			
		// 生き残りがいる場合、ディーラーのスコアが17以上になっていれば終了
		return calculateScore(CPUCard) >= 17;
	}
	
	// 次のラウンドへ移行する準備メソッド
	public void nextRound() {
		//残り人数のカウント
		int aliveCount = 0;
		for (int i = 0; i < userCount; i++) {
			// 所持チップが0より大きいプレイヤーがいれば生き残りとみなす
			if (userChips.get(i) > 0) {
				aliveCount++;
			}
		}
		
		//2人以上でプレイする時もし1人以外が破産していたら、最大ラウンド数に達していなくても即ゲーム終了
		if ((userCount > 1 && aliveCount <= 1) || (userCount == 1 && aliveCount == 0)) {
			isGameOver = true;
			return;
		}
		
		//ラウンド数のカウント+1
		currentRound += 1;
		//設定されたラウンド数まで続ける
		if (currentRound > maxRounds) {
			isGameOver = true;
			return;
		}
		
		//全ユーザーのベット額をリセット
		for (int i = 0; i < userCount; i++) {
			this.userBets.set(i, 0);
		}
		
		//全ユーザーの手札をリセット
		if (this.userCard != null) {
			for (int i = 0; i < userCount; i++) {
				this.userCard.get(i).clear();
			}
		}
		
		//ディーラーの手札をリセット
		if (this.CPUCard != null) {
			this.CPUCard.clear();
		}
		
		//ターンを最初に戻す
		currentUserIndex = 0;
		//ラウンド開始時ユーザー1が破産していればスキップ
		while (currentUserIndex < userCount && isUserOut(currentUserIndex)) {
			currentUserIndex += 1;
		}
	}
	
	//チップの多い順（降順）にソートされたプレイヤー結果のリストを取得するメソッド
	public List<PlayerResult> getSortedResults() {
		List<PlayerResult> list = new ArrayList<>();
		for (int i = 0; i < this.userCount; i++) {
			//ユーザー毎のチップ数をlistに追加
			list.add(new PlayerResult(i, this.userChips.get(i)));
		}
		
		// チップ数の多い順（降順）にソート
		list.sort((p1, p2) -> Integer.compare(p2.getChips(), p1.getChips()));
		return list;
	}
	
	//リザルト画面でチップ順にソートして表示するための補助クラス
	public static class PlayerResult {
		private final int originalIndex; // 0ならログインユーザー
		private final int chips;
			
		public PlayerResult(int originalIndex, int chips) {
			this.originalIndex = originalIndex;
			this.chips = chips;
		}
			
		public int getOriginalIndex() { return originalIndex; }
		public int getChips() { return chips; }
	}
}
