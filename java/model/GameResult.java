package model;

import java.time.LocalDateTime;
import java.util.Map;

public class GameResult {
	private String sessionId;
	private GameType gameType;
	private Map<String, Integer> rankings;
	private Map<String, String>  details;
	private LocalDateTime endedAt;
	
public GameResult(String sessionId, GameType gameType, Map<String, Integer> rankings, Map<String, String> details){
	this.sessionId = sessionId;
	this.gameType = gameType;
	this.rankings = rankings;
	this.details = details;
	this.endedAt = LocalDateTime.now();
}
	
	public String getSessionId() {return sessionId;}
	public GameType getGameType() {return gameType;}
	public Map<String, Integer> getRankings() {return rankings;}
	public Map<String, String>getDetails(){return details;}
	public LocalDateTime endedAt() {return endedAt;}

	
}
	

