package model;

import java.util.List;

public class HumanPlayer extends Player {

    // コンストラクタ：親クラス（Player）のコンストラクタを呼び出す
    public HumanPlayer(String playerId, String name) {
        super(playerId, name);
    }

    // サーブレットから直接呼び出すための、あなたが作った大富豪専用のメソッド
    public boolean playerTurn(Daifugo game, List<TrumpCard> selectedCards) {
    	//【デバック用】
    	if (selectedCards == null || selectedCards.isEmpty()) {
            System.out.println("★【ログ】あなた がパスしました。");
        } else {
            System.out.println("★【ログ】あなた がカードを出しました: " + selectedCards);
        }
        // 大富豪のルール判定（submitCards）にそのまま丸投げして結果を返す
        return game.submitCards(this.getName(), selectedCards);
    }

    // 親クラスで定義されている抽象メソッドの「実装義務」を果たすための枠
    @Override
    public void playTurn(Session session) {
        // 現時点では、別の人が本物を作るまでのダミーなので、
        // 中身は空っぽのままで放置して大丈夫
    }
}