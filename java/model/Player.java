package model;

public abstract class Player {
    private String playerId;
    private String name;

    public Player(String playerId, String name) {
        this.playerId = playerId;
        this.name = name;
    }

    public String getPlayerId() {
        return this.playerId;
    }

    public String getName() {
        return this.name;
    }

    public abstract void playTurn(Session session);
}