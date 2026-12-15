package model;


// 全ゲームの進行クラスに implements させる共通インターフェース
public interface Session {
    // 必要に応じて共通メソッド（例: boolean isFinished();）を後から追加できます

TrumpCard getNowCard();
TrumpCard drawCard();

}