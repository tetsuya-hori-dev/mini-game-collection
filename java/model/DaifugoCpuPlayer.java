package model;

import java.util.ArrayList;
import java.util.List;

public class DaifugoCpuPlayer extends Player {
	private int difficulty;//難易度
	
	public DaifugoCpuPlayer(String playerId, String name, int difficulty){
		super(playerId, name);
		this.difficulty = difficulty;
	}
	
	//CPUターンの処理
	public void cpuTurn(Daifugo game) {
		String myName = this.getName();
		List<TrumpCard> myHand = game.getHands().get(myName);
		List<TrumpCard> fieldCards = game.getFieldCards();
		
		// 誰のターンで、手札が何枚あるか表示
		System.out.println("★【CPU思考】 " + myName + " のターンです（難易度: " + difficulty + "）手札枚数: " + myHand.size());
		System.out.println("   - 現在の場札: " + fieldCards);
		
		boolean isFieldEmpty = (fieldCards == null || fieldCards.isEmpty());
		
		//手札を数字ごとグループ化
		java.util.Map<Integer, List<TrumpCard>> numberGroups = new java.util.HashMap<>();
		List<TrumpCard> jokerList = new ArrayList<>();
		
		for(TrumpCard card : myHand) {
			if("JOKER".equals(card.getSuit())) {
				jokerList.add(card);
				continue;
			}
			int num = card.getNumber();
			numberGroups.putIfAbsent(num, new ArrayList<>());
			// 手札のオブジェクトをそのまま使い回すと重複の危険があるため、
			// 純粋にそのカードの複製を作ってマップに格納します
			TrumpCard cardCopy = new TrumpCard(card.getSuit(), card.getNumber());
			cardCopy.setWildNumber(card.getWildNumber());
						
			numberGroups.get(num).add(cardCopy);
		}
		
		//場に出せる条件を満たすグループ候補集合
		List<List<TrumpCard>> playableGroups = new ArrayList<>();
		
		for(java.util.Map.Entry<Integer, List<TrumpCard>> entry : numberGroups.entrySet()) {
			int baseNum = entry.getKey();
			List<TrumpCard> group = entry.getValue();
			int normalCount = group.size();
			
			// 場にカードがない場合は1枚から持っている枚数分すべて、場にある場合はその枚数だけターゲットにする
			List<Integer> targetSizes = new ArrayList<>();
			if(isFieldEmpty) {
				targetSizes.add(normalCount + jokerList.size());
			} else {
				targetSizes.add(fieldCards.size());
			}
			
			for(int requestSize : targetSizes) {
				
				// パターンA：通常カードだけで必要枚数を満たしている場合（requiredSizeをrequestSizeに変更）
				if(normalCount >= requestSize) {
					List<TrumpCard> candidateGroup = new ArrayList<>(group.subList(0, requestSize));
					if(isPlayableGroup(candidateGroup, fieldCards, game)) {
						playableGroups.add(candidateGroup);
					}
				}
				
				// パターンB: JOKERを混ぜれば必要枚数に届く場合
				if(normalCount < requestSize && normalCount + jokerList.size() >= requestSize && !jokerList.isEmpty()) {
					List<TrumpCard> candidateGroup = new ArrayList<>(group);
					int needed = requestSize - normalCount;
					
					for(int i = 0; i < needed; i++) {
						TrumpCard originalJoker = jokerList.get(i); 
						TrumpCard jokerCopy = new TrumpCard("JOKER", originalJoker.getNumber());
						jokerCopy.setWildNumber(baseNum); 
						
						candidateGroup.add(jokerCopy);
					}
					
					if(isPlayableGroup(candidateGroup, fieldCards, game)) {
						playableGroups.add(candidateGroup);
					} else {
						//ダメだったらJOKERをまっさらに戻す
						for(int i = 0; i < needed; i++) {
							jokerList.get(i).setWildNumber(16);
						}
					}
				}
			}
		}
		
		// パターンC: JOKER単体（またはJOKERのみ複数）で出せる場合
		int maxJokerSize = isFieldEmpty ? jokerList.size() : fieldCards.size();
		for(int requiredSize = 1; requiredSize <= maxJokerSize; requiredSize++) {
			if(jokerList.size() >= requiredSize) {
				List<TrumpCard> jokerCandidate = new ArrayList<>();
				for(int i = 0; i < requiredSize; i++) {
					TrumpCard joker = jokerList.get(i);
					joker.setWildNumber(16);
					jokerCandidate.add(joker);
				}
				
				if(isPlayableGroup(jokerCandidate, fieldCards, game)) {
					playableGroups.add(jokerCandidate);
				}
			}
			if(!isFieldEmpty) break;
		}
		
		// 出せるものがなければパス
		if(playableGroups.isEmpty()) {
			System.out.println("   → " + myName + " は出せるカードがないため【パス】します。");
			game.passTurn(myName);
			return;
		}
		
		System.out.println("   → " + myName + " が出せる候補グループ一覧: " + playableGroups);
		
		// 3. 2やJOKERを含まない「安全なグループ」を抽出する
		List<List<TrumpCard>> safeGroups = new ArrayList<>();
		for(List<TrumpCard> group : playableGroups) {
			boolean containsSpecial = false;
			for(TrumpCard card : group) {
				int num = card.getNumber();
				if("JOKER".equals(card.getSuit()) || num == 2 || num == 13 || num == 12 || num == 1) {
					containsSpecial = true;
					break;
				}
			}
			if(!containsSpecial) {
				safeGroups.add(group);
			}
		}
		
		// 安全なグループがなければ、仕方なく全候補グループを使う
		List<List<TrumpCard>> chooseGroups = new ArrayList<>();
		if(!safeGroups.isEmpty()){
			chooseGroups = safeGroups;
		} else {
			if(difficulty <= 2 && myHand.size() > 2 && fieldCards != null && !fieldCards.isEmpty()) { 
				System.out.println("   → " + myName + " は強力なカードを温存するため【パス】します。");
				game.passTurn(myName);
				return;
			} else {
				// 場札が空のときは、一番弱いカードを場に強制提出するルートに進む
				chooseGroups = playableGroups;
			}
		}
		
		// 4. グループの強さの弱い順に並び替える
		chooseGroups.sort((g1, g2) -> Integer.compare(game.getCardStrength(g1.get(0)), game.getCardStrength(g2.get(0))));
		
		// 5. 難易度ごとにグループからどのカードを出すか決める
		List<TrumpCard> targetCards = new ArrayList<>();
		switch(difficulty) {
		case 1: // ランダム
			int index = new java.util.Random().nextInt(chooseGroups.size());
			targetCards.addAll(chooseGroups.get(index));
			break;
			
		case 2: // 一番弱いグループ（節約）
			targetCards.addAll(chooseGroups.get(0));
			break;
			
		case 3: // 一番強いグループ（制圧）
			targetCards.addAll(chooseGroups.get(chooseGroups.size() - 1));
			break;

		default:
			targetCards.addAll(chooseGroups.get(0));
			break;
		}
		
		System.out.println("   → " + myName + " はこのカードを出します: " + targetCards);
		
		boolean success = game.submitCards(myName, targetCards);
		if(success) {
			System.out.println("   ✅ " + myName + " のカード出し成功！次の人へ回します。");
		} else {
			System.out.println("   ❌ " + myName + " のカード出しが弾かれました（強制パス）。");
			game.passTurn(myName);
		}
	}
	// グループ単位で場に出せるか判定するメソッド
	public boolean isPlayableGroup(List<TrumpCard> group, List<TrumpCard> fieldCards, Daifugo game) {
		if(fieldCards == null || fieldCards.isEmpty()) {
			return true;
		}
		
		if(group.size() != fieldCards.size()) {
			return false;
		}
		
		if(game.isLock()) {
			TrumpCard fieldFirst = fieldCards.get(0);
			for(TrumpCard card : group) {
				if(!card.getSuit().equals(fieldFirst.getSuit()) && !"JOKER".equals(card.getSuit())) {
					return false;
				}
			}
		}
		
		int myStrength = game.getCardStrength(group.get(0));
		int fieldStrength = game.getCardStrength(fieldCards.get(0));
		return myStrength > fieldStrength;
	}
	
	// 互換性のための残し（古い1枚出しチェック用）
	public boolean isPlayable(TrumpCard card, List<TrumpCard> fieldCards, Daifugo game) {
		List<TrumpCard> singleGroup = new ArrayList<>();
		singleGroup.add(card);
		return isPlayableGroup(singleGroup, fieldCards, game);
	}
	
	public void playTurn(Session session) {
		cpuTurn((Daifugo)session);
	}
}