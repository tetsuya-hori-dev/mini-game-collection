package model;

import java.util.Random;

// Playerへの依存を完全に無くし、単独で動くクラスにします
public class CPUPlayer {
	private String id;
	private String name;
	private Random random;

	public CPUPlayer(String id, String name) {
		this.id = id;
		this.name = name;
		this.random = new Random();
	}

	public String getName() {
		return this.name;
	}

	public String playTurn(LiarsDice game) {
		int currentCount = game.getCurrentBidCount();
		int currentValue = game.getCurrentBidValue();

		if (currentCount > 0) {
			if (currentCount >= 7 || random.nextInt(100) < 30) {
				String resultMessage = game.challenge(this.name);
				return this.name + " がダウト（チャレンジ）を宣言！ ➔ " + resultMessage;
			}
		}

		int nextCount = currentCount;
		int nextValue = currentValue;

		if (currentCount == 0) {
			nextCount = 2;
			nextValue = random.nextInt(6) + 1;
		} else {
			if (currentValue < 6 && random.nextBoolean()) {
				nextValue++;
			} else {
				nextCount++;
			}
		}

		game.bid(this.name, nextCount, nextValue);
		return this.name + " が ［" + nextCount + " 個］の ［" + nextValue + " の目］と宣言しました。";
	}
}