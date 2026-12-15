package model;

import java.util.List;
import java.util.Map;

public class LiarsDice implements LiarsDiceSession {
	private Map<String, List<Integer>> playerDices;
	private List<String> playerList;
	private Map<String, Integer> playerLives;
	private String currentTurnUser;
	private int currentBidCount;
	private int currentBidValue;
	private String lastBidUser;
	private boolean isFinished;

	// ① 初期化と初回ロール
	public void roll(List<String> usernames) {
		this.playerList = usernames;
		this.playerDices = new java.util.HashMap<>();
		this.playerLives = new java.util.HashMap<>();

		for (String username : usernames) {
			this.playerLives.put(username, 2);
		}

		if (this.playerList != null && !this.playerList.isEmpty()) {
			this.currentTurnUser = this.playerList.get(0);
		}

		this.currentBidCount = 0;
		this.currentBidValue = 0;
		this.isFinished = false;

		this.roll();
	}

	// ② 全員のダイスを振る
	public void roll() {
		if (this.playerDices == null) {
			this.playerDices = new java.util.HashMap<>();
		}

		for (String username : playerList) {
			int life = this.playerLives.get(username);

			if (life >= 1) {
				java.util.List<Integer> dices = new java.util.ArrayList<>();
				java.util.Random random = new java.util.Random();

				for (int i = 0; i < 5; i++) {
					int diceValue = random.nextInt(6) + 1;
					dices.add(diceValue);
				}

				this.playerDices.put(username, dices);
			}
		}
	}

	// ③ ビッド（コール）する
	public boolean bid(String username, int count, int value) {
		boolean isValid = false;

		if (count > this.currentBidCount) {
			isValid = true;
		} else if (count == this.currentBidCount && value > this.currentBidValue) {
			isValid = true;
		}

		if (!isValid) {
			return false;
		}

		this.currentBidCount = count;
		this.currentBidValue = value;
		this.lastBidUser = username;

		this.nextTurn();

		return true;
	}

	// ④ チャレンジする
	public String challenge(String username) {
		int actualCount = 0;
		for (List<Integer> dices : this.playerDices.values()) {
			for (int dice : dices) {
				if (dice == this.currentBidValue) {
					actualCount++;
				}
			}
		}

		String loser;
		String resultMessage;

		if (actualCount >= this.currentBidCount) {
			loser = username;
			resultMessage = "本当だった (" + loser + "の負け)";
		} else {
			loser = this.lastBidUser;
			resultMessage = "嘘だった (" + loser + "の負け)";
		}

		int currentLife = this.playerLives.get(loser);
		this.playerLives.put(loser, currentLife - 1);

		int aliveCount = 0;
		for (int life : this.playerLives.values()) {
			if (life >= 1) {
				aliveCount++;
			}
		}

		if (aliveCount <= 1) {
			this.isFinished = true;
		}

		// ==========================================
		// 追加：次ラウンドに向けた初期化処理
		// ==========================================
		this.currentBidCount = 0;
		this.currentBidValue = 0;
		this.lastBidUser = null;

		this.currentTurnUser = loser;

		if (this.playerLives.get(loser) <= 0) {
			this.nextTurn();
		}

		return resultMessage;
	}

	// ⑤ 次のターンへ
	public void nextTurn() {
		int currentIndex = this.playerList.indexOf(this.currentTurnUser);

		for (int i = 1; i <= this.playerList.size(); i++) {
			int nextIndex = (currentIndex + i) % this.playerList.size();
			String nextUser = this.playerList.get(nextIndex);

			if (this.playerLives.get(nextUser) >= 1) {
				this.currentTurnUser = nextUser;
				break;
			}
		}
	}

	// ==========================================
	// 追加：Session実装のためのメソッド & 画面用のゲッター
	// ==========================================
	@Override
	public boolean isFinished() {
		return this.isFinished;
	}

	public String getCurrentTurnUser() {
		return this.currentTurnUser;
	}

	public int getCurrentBidCount() {
		return this.currentBidCount;
	}

	public int getCurrentBidValue() {
		return this.currentBidValue;
	}

	public String getLastBidUser() {
		return this.lastBidUser;
	}

	public Map<String, Integer> getPlayerLives() {
		return this.playerLives;
	}

	public List<Integer> getPlayerDices(String username) {
		return this.playerDices.get(username);
	}
}