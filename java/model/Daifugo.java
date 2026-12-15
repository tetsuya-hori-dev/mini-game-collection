package model;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Daifugo implements Serializable {
	private Map<String, List<TrumpCard>> hands;     // 各プレイヤーの手札
    private List<TrumpCard> fieldCards;             // 現在場に出ているカードのリスト
    private String currentTurnUser;                 // 現在の手番のユーザー名
    private Map<String, Boolean> passFlags;         // 各プレイヤーのパス状態
    private boolean isRevolution;                   // 革命中フラグ
    private boolean isLock;                         // 縛り状態フラグ
    private List<String> rankings;
    private List<Player> players;					//参加プレイヤーを保存
    private String lastPlayUser;					//誰がカードを出したか保存
    public boolean isEightCut = false;				//8切りが起きた瞬間だけtrueにする
    public boolean isSpade3Cut = false; 			//スペ3返しが起きた瞬間だけtrueにするフラグ
    public List<String> eightSuits = new ArrayList<>();	//8切りされたカードのマークを記憶するリスト
    public boolean justRevAndEight = false;			//革命と8切り同時フラグ
    
	public Daifugo (List<Player> players, int jokerCount) {
		this.players = players;
		//プレイヤーの順番をシャッフルする
		java.util.Collections.shuffle(players);
		if (players != null && !players.isEmpty()) {
		    this.currentTurnUser = players.get(0).getName(); // 0番目の人の名前を自動取得
		}
		this.hands = new HashMap<>();
        this.fieldCards = new ArrayList<>(); // 最初は場にカードがないので空
        this.passFlags = new HashMap<>();
        this.rankings = new ArrayList<>();  // 最初は誰も上がっていないので空

     // 参加する各プレイヤーの「手札」と「パスフラグ」の初期状態を準備
        for (Player p : players) {
            // Playerクラスにある名前取得ゲッターを呼び出し
            String name = p.getName();
            this.hands.put(name, new ArrayList<>()); // 空の手札ポケットを用意
            this.passFlags.put(name, false);	// 最初は全員パスしていないからfalse
        }

        List<TrumpCard> deck = TrumpCard.createStandardDeck();

		//ジョーカーを山札に追加
		for (int i= 0; i < jokerCount; i++) {
			deck.add(new TrumpCard("JOKER", 16));
		}
		TrumpCard.shuffleDeck(deck);//山札シャッフル
		//カードを全員に配る
		distributeCards(deck);
		// 【デバッグ用】全員に配られた手札をコンソールに綺麗に書き出します！
			System.out.println("====== 🃏【初期手札の配布ログ】=======");
			for (Player p : this.getPlayers()) {
				String name = p.getName();
				List<TrumpCard> hand = this.hands.get(name);
					
				System.out.print("👤 " + name + " の手札 [" + (hand != null ? hand.size() : 0) + "枚]: ");
				if (hand != null) {
					for (TrumpCard card : hand) {
						// スートと数字を横一列に並べて出力
						System.out.print("[" + card.getSuit() + " " + card.getNumber() + "] ");
					}
				}
					System.out.println(); // プレイヤーごとに改行
			}
				System.out.println("======================================");

		// 初期状態のフラグ設定
        this.isRevolution = false; // 通常状態
        this.isLock = false;       // 縛りなし
        this.isEightCut = false;	//8切りなし
        this.currentTurnUser = players.get(0).getName(); // リストの先頭の人からスタート
    }
	// 現在のisRevolutionを通常時から革命時（またはその逆）へと反転
	// 「!」を付けることで、trueならfalseに、falseならtrueに切り替わる
	public void toggleRevolution() {
		this.isRevolution = !this.isRevolution;
	}

	//山札からカードを分配
	private void distributeCards(List<TrumpCard> deck) {
		int playerCount = this.hands.size();
		 //参加者の名前リストを取り出す
		List<String> names = new ArrayList<>(this.hands.keySet());

		//山札が空になるまでプレイヤー人数分ループ
		for (int i= 0; i < deck.size(); i++) {
			//配る相手とカードを取得
			 String receiverName = names.get(i % playerCount); 
	         TrumpCard card = deck.get(i);
			// handCardsにカードを直接追加
	         this.hands.get(receiverName).add(card);
		}
	}
	
	public boolean submitCards(String userName, List<TrumpCard> selectedCards) {
		// 直前が8切り、またはスペ3返し状態だったら、新しくカードを出す前に前回の場札を完全に流す
		if (this.isEightCut || this.isSpade3Cut) {
			this.fieldCards.clear();
		}
		this.isEightCut = false;	// 前回の8切りフラグは下げる
		this.eightSuits.clear();
		this.isSpade3Cut = false;
		this.justRevAndEight = false; // 今回の同時フラグも一旦リセット

		if(selectedCards == null || selectedCards.isEmpty()) {
			return false;			//何も選択されていなければ拒否
		}
		
		boolean isSpe3Gaeshi = false;
		if (this.fieldCards != null && !this.fieldCards.isEmpty()) {
			boolean isFieldSingleJoker = (this.fieldCards.size() == 1 && "JOKER".equals(this.fieldCards.get(0).getSuit()));
			boolean isMySingleSpade3 = (selectedCards.size() == 1 && "SPADE".equals(selectedCards.get(0).getSuit()) && selectedCards.get(0).getNumber() == 3);
			if (isFieldSingleJoker && isMySingleSpade3) {
				isSpe3Gaeshi = true; // スペ3返し確定！
			}
		}
		
		int myCount = selectedCards.size();//今回出そうとしている手札
		
		if (!isSpe3Gaeshi) {
			//JOKERの変身処理
			TrumpCard jokerCard = null;
			int partnerNumber = -1; // 相方のカードの数字を入れる箱
			
			for (TrumpCard card : selectedCards) {
				if ("JOKER".equals(card.getSuit())) {
					jokerCard = card;
				} else {
					partnerNumber = card.getNumber();
				}
			}
			
			if (jokerCard != null) {
				if (selectedCards.size() > 1 && partnerNumber != -1) {
					jokerCard.setWildNumber(partnerNumber);
				} else {
					jokerCard.setWildNumber(16);
				}
			}
			
			//複数枚出す場合、選んだカードが全て同じか確認
			if(myCount >= 2) {
				int firstNumber = selectedCards.get(0).getWildNumber();
				for(TrumpCard card : selectedCards) {
					if("JOKER".equals(card.getSuit())){
						continue;
					}
					if(card.getWildNumber() != firstNumber) {
						return false;
					}
				}
			}

			//すでに場にカードがでている場合
			if(this.fieldCards != null && !this.fieldCards.isEmpty()) {
				boolean isFieldSingleJoker = (this.fieldCards.size() == 1 && "JOKER".equals(this.fieldCards.get(0).getSuit()));
				boolean isMySingleSpade3 = (selectedCards.size() == 1 && "SPADE".equals(selectedCards.get(0).getSuit()) && selectedCards.get(0).getNumber() == 3);
				
				if (isFieldSingleJoker && isMySingleSpade3) {
					System.out.println("【ログ】スペ3返しの条件をクリアしました。");
				} else {
					int fieldCount = this.fieldCards.size();
					if (myCount != fieldCount) {
						return false;
					}
				}
				
				TrumpCard myFirstCard = selectedCards.get(0);
				if ("JOKER".equals(myFirstCard.getSuit()) && selectedCards.size() > 1) {
					myFirstCard = selectedCards.get(1); 
				}
				
				TrumpCard fieldFirstCard = this.fieldCards.get(0);
				int myStrength = getCardStrength(myFirstCard);
				int fieldStrength = getCardStrength(fieldFirstCard);
				
				if(myStrength <= fieldStrength) {
					return false;
				}
			
				// 1枚出しのときの縛りルール処理
				if (myCount == 1) {
					boolean isMyCardJoker = "JOKER".equalsIgnoreCase(myFirstCard.getSuit());
					if (this.isLock) {
						if (!isMyCardJoker && !myFirstCard.getSuit().equals(fieldFirstCard.getSuit())) {
							return false;
						}
					}
					if (!isMyCardJoker && !this.fieldCards.isEmpty() && myFirstCard.getSuit().equals(fieldFirstCard.getSuit())) {
						this.isLock = true;
					}
				}
			}
		} else {
			System.out.println("【ログ】スペ3返しの条件をクリアしました。通常チェックをすべてスキップします。");
		}

		// 手札から選択されたカードを削除
		List<TrumpCard> playerHand = this.hands.get(userName);
		if (playerHand != null) {
			for (TrumpCard selectCard : selectedCards) {
				for (int i = 0; i < playerHand.size(); i++) {
					TrumpCard handCard = playerHand.get(i);
					if (handCard.getSuit().equals(selectCard.getSuit()) && handCard.getNumber() == selectCard.getNumber()) {
						playerHand.remove(i);
						break; 
					}
				}
			}
			
			// 上がり判定
			if(playerHand.isEmpty()) {
				if(!this.rankings.contains(userName)){
					this.rankings.add(userName);
				}
			}
			
			if (this.rankings.size() == this.getPlayers().size() - 1) {
				for (Player p : this.getPlayers()) {
					if (!this.rankings.contains(p.getName())) {
						this.rankings.add(p.getName()); 
						this.currentTurnUser = ""; 
						break;
					}
				}
			}
		}

		this.passFlags.put(userName, false);
		this.lastPlayUser = userName;
  
		// ① 8切りのルール
		boolean isEightTriggered = (!selectedCards.isEmpty() && selectedCards.get(0).getWildNumber() == 8);
		
		if (isEightTriggered) {
			this.eightSuits.clear();
			for (TrumpCard card : selectedCards) {
				this.eightSuits.add(card.getSuit());
			}
			this.fieldCards.clear(); 
			this.isLock = false;     
			
			for (Player p : this.getPlayers()) {
				this.passFlags.put(p.getName(), false);
			}			
			
			this.currentTurnUser = userName;
			this.lastPlayUser = userName;
			this.isEightCut = true;
			
			boolean isRevolutionTriggered = (myCount >= 4);
			if (isRevolutionTriggered) {
				toggleRevolution();
				this.justRevAndEight = true;
				System.out.println("【ログ】革命と8切りが同時に発動しました！");
			} else {
				System.out.println("【ログ】8切りが発動しました！");
			}
			return true; 
		}
			
		// ② スペ3返しのルール
		if (isSpe3Gaeshi) {
			this.fieldCards.clear();
			TrumpCard copyCard = new TrumpCard(selectedCards.get(0).getSuit(), selectedCards.get(0).getNumber());
			this.fieldCards.add(copyCard);
			this.isLock = false;     

			for (Player p : this.getPlayers()) {
				this.passFlags.put(p.getName(), false);
			}			
			this.currentTurnUser = userName;
			this.lastPlayUser = userName;
			this.isSpade3Cut = true; 
			
			System.out.println("【ログ】スペ3返しが成功！");			
			return true; 
		}
		
		// ③ 通常のカード出し
		this.fieldCards.clear(); 
		for (TrumpCard card : selectedCards) {
			TrumpCard copyCard = new TrumpCard(card.getSuit(), card.getNumber());
			copyCard.setWildNumber(card.getWildNumber());
			this.fieldCards.add(copyCard);
		}
		
		if (myCount >= 4) {
			toggleRevolution();
			System.out.println("【ログ】革命が発動しました！");
		}
		
		moveNextPlayer();
		return true;
	}
	//パス機能
	public boolean passTurn (String userName) {
		if (this.isEightCut || this.isSpade3Cut) {
	        this.fieldCards.clear();
	    }
		this.isEightCut = false;
		this.isSpade3Cut = false;
		this.justRevAndEight = false;
		//場にカードが出ていない状況ではパスをさせない
		if(this.fieldCards == null || this.fieldCards.isEmpty()){
			System.out.println("場にカードが出ていない！");
			return false;
		}
		
		//パスしたプレイヤーを記録
		this.passFlags.put(userName, true);
		if ("あなた".equals(userName)) {
	        System.out.println("★【ログ】あなた がパスしました。");
	    }
		
		int activePlayersWithNoPass = 0;
		for (Player p : this.getPlayers()) {
			String name = p.getName();
			// 最後にカードを出した人（lastPlayUser）もカウントから除外
			if (!this.rankings.contains(name) 
	                && !this.passFlags.get(name) 
	                && !name.equals(this.lastPlayUser)) {
	            activePlayersWithNoPass++;
	        }
	    }
		// も自分以外が全員パス状態なら
		if (activePlayersWithNoPass == 0) {
			this.fieldCards.clear(); // 場の強力なカードをきれいに消去
			this.isLock = false;     // 縛り状態も完全に解除
			this.currentTurnUser = this.lastPlayUser;// 最後にカードを出した人を親にする
			
			// 全員のパス記録をリセットし、次のターンへ全員を復帰
			for (Player p : this.getPlayers()) {
				this.passFlags.put(p.getName(), false);
			}
			// 場が流れたので、currentTurnUserを「最後にカードを出した人」にセット
			if (this.lastPlayUser != null) {
				this.currentTurnUser = this.lastPlayUser;
			} else {
				this.currentTurnUser = userName; 
			}
			while (this.rankings.contains(this.currentTurnUser)) {
				this.moveNextPlayer(); // 生存者を見つけるまで部屋を進める
			}
			System.out.println("【ログ】全員がパスしたため、場が流れました！");
			return true;
		}
		// 次のプレイヤーへ手番を回す
		moveNextPlayer();
		return true;
	}

	public void moveNextPlayer() {
		// スタート時に決定して固定されている「本物のプレイヤー名簿」から順番を作成
		List<String> names = new ArrayList<>();
			for (Player p : this.getPlayers()) {
				names.add(p.getName()); 
				}
		//参加者の人数を確認
		int playerCount = names.size();
		// 現在の人が、リストの何番目にいるかを探す
		int currentIndex = names.indexOf(this.currentTurnUser);
		//次の番が回ってくるプレイヤーを順番に調べる
		for (int i = 1; i <= playerCount; i++) {
	        // 次の候補の番号を計算する
			//,名簿の最後を超えたら自動的に先頭に戻るよう％を使う
	        int nextIndex = (currentIndex + i) % playerCount;	        
	        // 番号から、その人の名前を取り出す
	        String nextUser = names.get(nextIndex);
	     // 7. もし「パスしていない」かつ「まだ上がっていない」なら、その人に決定
	        if (!this.passFlags.get(nextUser) && !this.rankings.contains(nextUser)) {
	            
	            // 手番をこの人に更新する
	            this.currentTurnUser = nextUser;
	            
	            // 次の人が見つかったので、このメソッドの処理をここで終了する
	            return;
	        }
		}
	}
	
	//大富豪の強さ定義
	public int getCardStrength(TrumpCard card) {
		if ("JOKER".equals(card.getSuit()) && card.getWildNumber() == 16) {
			return 16; // 革命中でも最強の16点を保証
		}
		if ("JOKER".equals(card.getSuit())) {
			// もし単体出しではなく、相方の数字に化けているなら
			// 16点ではなく、相方の数字の強さを下で計算
			if (card.getWildNumber() != 16) {
				int wildNum = card.getWildNumber();
				// 化けた数字をベースに、通常・革命時の点数計算へ流す
				if (!this.isRevolution) {
					if (wildNum == 1) return 14;
					if (wildNum == 2) return 15;
					return wildNum;
				} else {
					if (wildNum == 2) return 3;
					if (wildNum == 1) return 4;
					return 18 - wildNum;
				}
			}
			return 16; // 単体出しなら常に16点
		}
		
		int number = card.getWildNumber(); 

		// 2. 通常時（isRevolution == false）
		if (!this.isRevolution) {
			if (number == 1) return 14; // Aは14点
			if (number == 2) return 15; // 2は15点
			return number;              // 3〜13はそのまま
		} 		
		// 3. 革命時（isRevolution == true）
		else {
			if (number == 2) return 3;  // 2が3点
			if (number == 1) return 4;  // Aが4点
			return 18 - number;         // 3は15点、13は5点
		}
	}
	//手札のマップをサーブレットへ渡すための定義
	public Map<String, List<TrumpCard>> getHands() {
	    return this.hands;
	}
	
	public List<TrumpCard> getFieldCards() {
		return this.fieldCards;
	}
	public String getCurrentTurnUser() {
		return this.currentTurnUser;
	}
	public List<Player> getPlayers() {
        return this.players;
    }
	//各プレイヤーのパス状態（Map）を返すゲッター
	public Map<String, Boolean> getPassFlags() {
		return this.passFlags;
	}
	//順位リスト
	public List<String> getRankings() {
		return this.rankings;
	}
	//現在の縛り状態
	public boolean isLock() {
		return this.isLock;
	}
	//現在の革命状態
		public boolean isRevolution() {
			return this.isRevolution;
		}
	//革命＆8切り同時
	public boolean isJustRevAndEight() {
		return this.justRevAndEight;
	}
}



