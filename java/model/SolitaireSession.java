package model;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class SolitaireSession {
	private List<List<TrumpCard>> 		tableau;	//場札の変数
	private Map<String,List<TrumpCard>> foundation; //組札の変数
	private List<TrumpCard> 			stockPile;	//山札の変数
	private List<TrumpCard> 			wastePile;	//捨て札の変数
	private long 						startTime;	//プレイ開始時刻の変数
	private boolean 					isCleared;	//ゲームクリアのフラグ用の変数
	private double 						clearTime = 0.0;//クリアタイムを保持する変数
	
	public List<TrumpCard> getStockPile() {
	    return stockPile;
	}
	public List<List<TrumpCard>> getTableau() {
        return tableau;
    }

    public Map<String, List<TrumpCard>> getFoundation() {
        return foundation;
    }

    public List<TrumpCard> getWastePile() {
        return wastePile;
    }

    public boolean isCleared() {
        return isCleared;
    }
	//カードは一番上にあるカードはリストなどの末尾になる
	//ソリティアのコンストラクタで初期配置を自動で行う
	public SolitaireSession(String userId) {
		//開始時刻を取得する
		this.startTime = System.currentTimeMillis();
		//クリア用のフラグ
		this.isCleared = false;
		//山札を作成
		stockPile = TrumpCard.createStandardDeck();
		//山札をシャッフル
		TrumpCard.shuffleDeck(stockPile);
		//場札の作成と一番手前を表にする
		this.tableau = new ArrayList<>();
		//ループで場札のリストを7つ作成
		for (int i = 0; i < 7; i++ ) {
			this.tableau.add(new ArrayList<>());
		}
		//ループで場札に枚数別にカードを追加し一番上のカードを表にする
		for (int i = 0; i < 7; i++) {
			for (int j = 0; j <= i;j++) {
				//変数カードに山札の先頭を代入し山札から消去
				TrumpCard card = this.stockPile.remove(stockPile.size()-1);
				//カードが一番上なら表に
				if (j == i) {
					card.setState(true);
				} else {
					//一番上でなければ裏に
					card.setState(false);
				}
				//場札に追加する
				this.tableau.get(i).add(card);
			}
		}
		//組札の初期化スート毎に組札を作成
		this.foundation = new HashMap<>();
		this.foundation.put("HEART",   new ArrayList<>());
		this.foundation.put("DIAMOND", new ArrayList<>());
		this.foundation.put("CLUB",    new ArrayList<>());
		this.foundation.put("SPADE",   new ArrayList<>());
		
		//捨て札の作成
		this.wastePile = new ArrayList<>();
	}
	
	//カードの移動処理をまとめたメソッド
	public boolean moveCard(int fromCol, int fromIndex, String targetType, int targetIndex) {
		//移動させる場札の列を取得
		List<TrumpCard> sourceColumn = tableau.get(fromCol);
	    //移動元の場札が空また移動させる枚数が場札の枚数より多い
		if (sourceColumn.isEmpty() || fromIndex < 0 || fromIndex >= sourceColumn.size()) {
	        return false;
	    }
	    //移動先が「場札（tableau）」の場合
	    if ("tableau".equals(targetType)) {
	        // 掴んだ位置から一番下までの枚数を計算する
	        int cardCount = sourceColumn.size() - fromIndex;
	        
	        // moveTableauToTableau(移動元列, 移動先列, 動かす枚数)
	        moveTableauToTableau(fromCol, targetIndex, cardCount);
	        return true;
	    }
	    
	    // 移動先が「組札（foundation）」の場合（※一番下のカード1枚を動かすとき）
	    else if ("foundation".equals(targetType)) {
	        if (fromIndex == sourceColumn.size() - 1) {
	            //すでにある場札から組札への移動メソッドを呼び出す！
	            moveTableauFoundation(fromCol);
	            return true;
	        }
	    }
	    return false;
	}
	
	//山札から捨て札へ、捨て札から山札へ移動するメソッド
	public void drawStock() {
		//山札が空でない時
		if (!stockPile.isEmpty()) {
			//山札からカードを一枚取り出す
			TrumpCard card = stockPile.remove(stockPile.size() - 1);
			//カードを表向きにする
			card.setState(true);
			//捨て札の先頭にカードを移動する
			wastePile.add(card);
		} else {
			//山札が空の時（捨て札をすべて山札に戻す）
			//捨て札が空でなければ
			while (!wastePile.isEmpty()) {
				// 捨て札の一番上のカードを1枚取得して削除
				TrumpCard card = wastePile.remove(wastePile.size() - 1);
				// カードを裏返す
				card.setState(false);
				// カードを山札に追加する
				stockPile.add(card);
			}
			// 捨て札が空になったので終了
			return;
		}
	}
	
	//カードを捨て札から組札へ移動させるメソッド(難しすぎるためほぼAIで作成)
	public void moveWasteToFoundation() {
		//捨て札が空なら終了
		if (wastePile.isEmpty()) {
			return;
		}
		//捨て札の一番上のカードを取得
		TrumpCard card = wastePile.get(wastePile.size() - 1);
		//カードが裏なら終了
		if (!card.getState()) {
			 return;
		}
		//変数suitにカードのスートを代入
		String suit = card.getSuit();
		//変数targetFoundationに該当する組札のリストを代入
		List<TrumpCard> targetFoundation = foundation.get(suit);
		//指定されたスートの組札が空なら
		if (targetFoundation.isEmpty()) {
			//カードが1の場合は
			if (card.getNumber() == 1) {
				//捨て札からカードを取得して捨て札からカードを消去
				wastePile.remove(wastePile.size() - 1);
				//組札の一番上に追加
				targetFoundation.add(card);
				//クリア判定
				isGameClear();
			} 
		} else {
			//空の組札で無ければ一番上のカードを変数lastCardに代入
			TrumpCard lastCard = targetFoundation.get(targetFoundation.size() - 1);
			//カードの数字が一番上のカードの数字より1大きいか比較
			if (card.getNumber() == lastCard.getNumber() + 1) {
				//1大きければ捨て札から取得して捨て札から消去
				wastePile.remove(wastePile.size() - 1);
				//組札の一番上に追加
				targetFoundation.add(card);
				//クリア判定
				isGameClear();
			}
		}	
	}
	//捨て札から場札へのメソッド
	public void moveWasteToTableau(int toIndex) {
		//捨て札が空なら終了
		if (wastePile.isEmpty()) {
			return;
		}
		//捨て札の一番上のカードを変数cardに代入
		TrumpCard card = wastePile.get(wastePile.size() - 1);
		//指定された移動先の場札の列を変数toColumnに代入
		List<TrumpCard> toColumn = tableau.get(toIndex);
		//カードが表かチェック裏なら終了
		if (!card.getState()) {
			return;
		}
		//移動先の場札の列が空なら
		if (toColumn.isEmpty()) {
			//cardが13ならカードを場札の列に追加しカードを消去
			if (card.getNumber() == 13) {
				//捨て札から取得して捨て札から消去
				wastePile.remove(wastePile.size() - 1);
				//場札の一番上に追加
				toColumn.add(card);
			}
			return;
		}
		//移動先の場札にカードがある場合
		//場札の一番上のカードを変数lastCardに代入
		TrumpCard lastCard = toColumn.get(toColumn.size() - 1);
		//カードが場札の一番上のカードより1小さくなければ終了
		if (card.getNumber() != lastCard.getNumber() - 1) {
			return;
		}
		//カードの色が同じであれば終了
		if (card.isRed() == lastCard.isRed()) {
			return;
		}
		//捨て札から消去
		wastePile.remove(wastePile.size() - 1);
		//場札の一番上に追加
		toColumn.add(card);
	}
	
	//場札から組札への移動メソッド
	public void moveTableauFoundation(int tableauIndex) {
		//指定された場札のインデックスを取得し変数sourceColumnに代入
		List<TrumpCard> sourceColumn = tableau.get(tableauIndex);
		//指定された場札が空なら終了
		if (sourceColumn.isEmpty()) {
			return;
		}
		//指定された場札の一番上のカードを変数cardに代入
		TrumpCard card = sourceColumn.get(sourceColumn.size() - 1);
		//カードが表かチェック裏なら終了
		if (!card.getState()) {
			return;
		}
		//変数suitにカードのスートを代入
		String suit = card.getSuit();
		//変数targetFoundationに該当する組札のリストを代入
		List<TrumpCard> targetFoundation = foundation.get(suit);
		//指定されたスートの組札が空なら
		if (targetFoundation.isEmpty()) {
			//カードが1の場合は
			if (card.getNumber() == 1) {
				//場札からカードを取得して場札からカードを消去
				sourceColumn.remove(sourceColumn.size() - 1);
				//組札の一番上に追加
				targetFoundation.add(card);
				//場札の一番上が裏なら表に
				flipTopCard(tableauIndex);
				//クリア判定
				isGameClear();
			} 
		} else {
			//空の組札で無ければ一番上のカードを変数lastCardに代入
			TrumpCard lastCard = targetFoundation.get(targetFoundation.size() - 1);
			//カードの数字が一番上のカードの数字より1大きいか比較
			if (card.getNumber() == lastCard.getNumber() + 1) {
				//1大きければ場札から取得して場札から消去
				sourceColumn.remove(sourceColumn.size() - 1);
				//組札の一番上に追加
				targetFoundation.add(card);
				//場札の一番上が裏なら表に
				flipTopCard(tableauIndex);
				//クリア判定
				isGameClear();
			}
		}	
	}
	
	//場札から場札へ移動させるメソッド
	public void moveTableauToTableau(int fromIndex, int toIndex, int cardCount) {
		//指定された移動元の場札の列を変数fromColumnに代入
		List<TrumpCard> fromColumn = tableau.get(fromIndex);
		//指定された移動先の場札の列を変数toColumnに代入
		List<TrumpCard> toColumn = tableau.get(toIndex);
		//移動元の場札が空なら終了
		if (fromColumn.isEmpty()) {
			return;
		}
		//移動させるカードが場札列の枚数より多いと終了
		if(cardCount > fromColumn.size()) {
			return;
		}
		//移動させるカードの枚数を取得し変数cardsに代入
		List<TrumpCard> sub = fromColumn.subList(fromColumn.size() - cardCount,fromColumn.size());
		List<TrumpCard> cards = new ArrayList<>(sub);
		//移動させるカードの束の一番下のカードを変数topCardに代入
		TrumpCard topCard = cards.get(0);
		//topCardが表かチェック裏なら終了
		if (!topCard.getState()) {
			return;
		}
		//移動先の場札の列が空なら
		if (toColumn.isEmpty()) {
			//topCardが13ならカードの束を場札の列に追加しカードの束を消去
			if (topCard.getNumber() == 13) {
				//場札に変数cardsを代入
				toColumn.addAll(cards);
				//cardsをクリア
				for (int i = 0; i < cardCount; i++) {
					fromColumn.remove(fromColumn.size() - 1);
				}
				//場札の一番上が裏なら表に
				flipTopCard(fromIndex);
			}
			return;
				
		}
		//移動先の場札にカードがある場合
		//場札の一番上のカードを変数lastCardに代入
		TrumpCard lastCard = toColumn.get(toColumn.size() - 1);
		//カードの束の一番下が場札の一番上のカードより1小さくない場合
		if (topCard.getNumber() != lastCard.getNumber() - 1){
			return;
		}
		//カードの色が同じなら終了
		if (topCard.isRed() == lastCard.isRed()) {
			return;
		}
		//上の条件を満たさなければcardsを追加
		toColumn.addAll(cards);
		//cardsをクリア
		for (int i = 0; i < cardCount; i++) {
			fromColumn.remove(fromColumn.size() - 1);
		}
		//場札の一番上が裏なら表に
		flipTopCard(fromIndex);
	}
	
	//組札から場札に移動させるメソッド
	public void moveFoundationuToTableau(String fromSuit, int toIndex) {	
		//移動させるスートを取得
		List<TrumpCard> targetFoundation = foundation.get(fromSuit);
		//移動先の場札の列を取得
		List<TrumpCard> sourceColumn = tableau.get(toIndex);
		//移動元の組札が空なら終了
		if (targetFoundation.isEmpty()) {
			return;
		}
		//移動させるスートの一番上のカードを取得
		TrumpCard card = targetFoundation.get(targetFoundation.size() - 1);
		//移動先の場札が空の場合
		if (sourceColumn.isEmpty()) {
			//移動させるカードが13なら
			if (card.getNumber() == 13) {
				//移動先の場札の列にカードを追加
				sourceColumn.add(card);
				//移動元の組札からカードを削除
				targetFoundation.remove(targetFoundation.size() - 1);	
			}
			return;
		}
		//移動先の場札の一番上のカードを取得
		TrumpCard lastCard = sourceColumn.get(sourceColumn.size() - 1);
		//移動させるカードが場札のカードより1小さくない時終了
		if (card.getNumber() != lastCard.getNumber() - 1) {
			return;
		}
		//移動させるカードが移動先のカードと同じ色なら終了
		if (lastCard.isRed() == card.isRed()) {
			return;
		}
		//組札からカードを消去
		targetFoundation.remove(card);
		//場札の一番上にカードを追加
		sourceColumn.add(card);
	}
	
	//場札の一番上に裏向きのカ－ドが来た時に自動で表になるメソッド
	public void flipTopCard(int toIndex) {
		//変数columnに場札の列を代入
		List<TrumpCard> column = tableau.get(toIndex);
		//場札が空なら終了
		if (column.isEmpty()) {
			return;
		}
		//変数cardに場札の一番上のカードをcardに代入
		TrumpCard card = column.get(column.size() - 1);
		//一番上のカードが表じゃなければ
		if (!card.getState()) {
			//カードを表にする
			card.setState(true); 
		}
	}
	
	//クリアタイムを取得するメソッド
	public double getClearTime() {
		// すでに計算済みのクリアタイムがあれば、それを返す
		if (clearTime > 0.0) {
			return clearTime;
		}
		// まだクリアしていない（または初めて計算する）場合
		long nowTime = System.currentTimeMillis();
		clearTime = (nowTime - startTime) / 1000.0;
	    
	    return clearTime;
	}
	
	//ゲームのクリア判定メソッド
	public boolean isGameClear() {
		if (this.isCleared) {
			return true;
		}
		//拡張for文でスート毎にループを回す
		for (List<TrumpCard> targetFoundation : foundation.values()) {
			//数字が13じゃなければ
			if (targetFoundation.size() != 13 ) {
				//falseを返す(ゲームが続く)
				return false;
			}
		}
		//13ならtrueをisClearedに代入
		this.isCleared = true;
		// ★クリアが確定した瞬間に一度タイムを計算して保持する！
		getClearTime();
		//trueを返す(ゲームクリア)
		return true;
	}
}
