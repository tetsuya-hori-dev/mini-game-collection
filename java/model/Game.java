package model;

public class Game {
    private String game_id;
    private String game_name;
    private GameType game_type;

    public Game(String game_id, String game_name, GameType game_type) {
        this.game_id = game_id;
        this.game_name = game_name;
        this.game_type = game_type;
    }

    public String getGameId() {
        return game_id;
    }

    public String getGameName() {
        return game_name;
    }

    public GameType getGameType() {
        return game_type;
    }
}