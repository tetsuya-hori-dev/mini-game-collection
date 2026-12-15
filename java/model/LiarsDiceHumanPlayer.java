package model;


/**
 * ライアーズダイス用の人間プレイヤークラス
 */
public class LiarsDiceHumanPlayer {

    private String playerId;
    private String name;


    /**
     * コンストラクタ
     *
     * @param playerId プレイヤーID
     * @param name プレイヤー名
     */
    public LiarsDiceHumanPlayer(
            String playerId,
            String name) {

        this.playerId = playerId;
        this.name = name;
    }


    /**
     * プレイヤーIDを取得
     *
     * @return プレイヤーID
     */
    public String getPlayerId() {

        return playerId;
    }


    /**
     * プレイヤー名を取得
     *
     * @return プレイヤー名
     */
    public String getName() {

        return name;
    }


    /**
     * ライアーズダイスでの人間プレイヤーのターン処理
     *
     * 現在はServlet側から直接操作するため、
     * 特別な処理は行わない。
     *
     * @param session ライアーズダイスの進行情報
     * @return 行動ログ
     */
    public String playTurn(
            LiarsDiceSession session) {

        return "";
    }
}