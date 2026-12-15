package model;

public enum GameType {
	Uno("Uno", "UNO", "multi_player"),
	Solitaire("solitaire", "ソリティア", "time_attack"),
	Daifugo("Daifugo", "大富豪", "multi_player"),
	LiersDice("LiersDice", "ライアーズダイス", "multi_player");
	
	private final String gameId;
	private final String gameName;
	private final String dbGameType;
	
	// コンストラクタ
	private GameType(String gameId, String gameName, String dbGameType) {
		this.gameId = gameId;
		this.gameName = gameName;
		this.dbGameType = dbGameType;
	}
	public String getGameId() { return this.gameId; }
	public String getGameName() { return this.gameName; }
	public String getDbGameType() { return this.dbGameType; }
}

