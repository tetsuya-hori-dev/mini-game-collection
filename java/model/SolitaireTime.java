package model;


import  java.sql.Timestamp;
//ソリティアのクリア記録(ランキング)を保持するデータクラス
public class SolitaireTime {
	private int 		id;		//記録用ID
	private int 		userId;	//ユーザーID
	private double 		clearTime;//クリアタイム
	private Timestamp 	playedAt ;//プレイ日時
	private String 		userName;//ユーザー名
	
	//コンストラクタ(データベースから取得した記録データをオブジェクトにする用)
	public SolitaireTime(int id, int userId, double clearTime,Timestamp playedAt, String userName){
		this.id 		= id;
		this.userId 	= userId;
		this.clearTime	= clearTime;
		this.playedAt 	= playedAt;
		this.userName 	= userName;	
	}
	//コンストラクタ(ゲームクリア時に新しく記録を保持する用)
	public SolitaireTime(String userName, double clearTime) {
		this.userName 	= userName;
		this.clearTime 	= clearTime;
	}
	//ゲッター
	public int 		 getId()		{return id;}
	public int 		 getUserId() 	{return userId;}
	public double 	 getClearTime() {return clearTime;}
	public Timestamp getPlayedAt() 	{return playedAt;}
	public String 	 getUserName() 	{return userName;}


}