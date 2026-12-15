package model;

import java.util.List;
import java.util.Random;

public class UnoCpuPlayer extends Player {

    // CPUの乱数処理に使用する
    private final Random random = new Random();

    public UnoCpuPlayer(String playerId, String name) {
        super(playerId, name);
    }

    /**
     * CPUのターンを実行する
     */
    public void playTurn(Session session) {
        if (session instanceof UnoSession) {
            UnoSession unoSession = (UnoSession) session;
            executeTurn(unoSession);
        }
    }

    /**
     * CPUの1ターン分の思考と行動を処理する
     */
    public boolean executeTurn(UnoSession session) {
        System.out.println("CPU " + this.getName() + " のターン開始");

        List<UnoCard> hand = session.getHands().get(this.getPlayerId());

        if (hand == null || hand.isEmpty()) {
            return false;
        }

        // 出せるカードを探す
        int playableIndex = -1;

        for (int i = 0; i < hand.size(); i++) {
            if (session.canPlayCard(hand.get(i))) {
                playableIndex = i;
                break;
            }
        }

        // 出せるカードがある場合
        if (playableIndex != -1) {
            UnoCard cardToPlay = hand.get(playableIndex);

            boolean played = session.playCard(
                this.getPlayerId(),
                playableIndex
            );

            // ワイルドカードならCPUが色を選ぶ
            if (played && cardToPlay.isWildCard()) {
                String[] colors = {"Red", "Blue", "Green", "Yellow"};
                String randomColor = colors[random.nextInt(colors.length)];
                session.handleWildCard(randomColor);
            }

            // UNO宣言判定
            List<UnoCard> currentHand = session.getHands().get(this.getPlayerId());

            if (played && currentHand != null && currentHand.size() == 1) {
                // 80%の確率でUNO宣言する
                boolean declareUno = random.nextInt(100) < 80;

                if (declareUno) {
                    session.declareUno(this.getPlayerId());
                }
            }

            System.out.println("CPU " + this.getName() + " のターン終了");
            return played;
        }

        // 出せるカードがなければカードを引く
        boolean drawn = session.drawCard(this.getPlayerId());

        // カードを引いたあとにパス（ターン終了）を呼び出して次に進める
        session.passTurn(this.getPlayerId());

        System.out.println("CPU " + this.getName() + " のターン終了");
        return drawn;
    }
}
