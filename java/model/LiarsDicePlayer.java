package model;


/**
 * ライアーズダイスで使用する
 * プレイヤーの基底クラス
 */
public abstract class LiarsDicePlayer {

    // プレイヤーID
    private String playerId;

    // プレイヤー名
    private String name;


    /**
     * コンストラクター
     *
     * @param playerId プレイヤーID
     * @param name プレイヤー名
     */
    public LiarsDicePlayer(
            String playerId,
            String name) {

        this.playerId = playerId;
        this.name = name;
    }


    /**
     * プレイヤーIDを取得する
     *
     * @return プレイヤーID
     */
    public String getPlayerId() {

        return this.playerId;
    }


    /**
     * プレイヤー名を取得する
     *
     * @return プレイヤー名
     */
    public String getName() {

        return this.name;
    }


    /**
     * ライアーズダイスで
     * プレイヤーのターンを実行する
     *
     * @param session ライアーズダイスのゲーム進行情報
     * @return プレイヤーの行動内容
     */
    public abstract String playTurn(
            LiarsDiceSession session
    );
}