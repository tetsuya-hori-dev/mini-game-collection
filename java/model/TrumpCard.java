package model;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
public class TrumpCard {
	private String 	suit;	//スート(トランプの柄)
	private int 	number;	//トランプのナンバー
	private boolean state;	//トランプの裏表の状態falseが裏trueが表
	private int wildNumber; // ジョーカーが化けるための箱
	
	//トランプ1枚分のインスタンス作るコンストラクタ
	public TrumpCard(String suit,int number) {
		this.suit 		= suit;
		this.number 	= number;
		this.state 		= false;//生成時は裏向き
		this.wildNumber = number;
	}
	
	//ゲッターセッター
	public String 	getSuit	 () 				  {return this.suit;}					
	public int 		getNumber() 				  {return this.number;}				
	public boolean	getState () 				  {return this.state;}				
	public void 	setState(boolean state) 	  {this.state = state;}
	public int 		getWildNumber() 			  { return this.wildNumber; }
	public void 	setWildNumber(int wildNumber) { this.wildNumber = wildNumber; }
	
	//トランプのデッキ(52枚)を作る
	public static List<TrumpCard> createStandardDeck() {
		List<TrumpCard> deck = new ArrayList<>();
		String[] suits = {"SPADE","HEART","DIAMOND","CLUB"};
		for (int i = 0; i < suits.length; i++) {
			for (int number = 1; number <= 13; number++) {
				deck.add(new TrumpCard(suits[i],number));
			}
		}
		return deck;
	}
	
	//トランプのデッキをランダムにシャッフルする
	public static void shuffleDeck(List<TrumpCard> deck) {
		Collections.shuffle(deck);
	}

	public boolean isRed() {
		if (this.suit.equals("HEART") || this.suit.equals("DIAMOND")) {
			return true;
		}
		return false;
	}
	@Override
	public String toString() {
		if ("JOKER".equals(this.suit)) {
			return "🃏JOKER";
		}
		return this.suit + "の" + this.number;
	}
}
