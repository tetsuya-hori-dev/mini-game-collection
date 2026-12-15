<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>遊び大全 - ブラックジャック</title>
<link rel="stylesheet" href="css/blackjack.css">
<style>
    .bj-score {
        font-size: 16px;
        color: #b2f2bb;
        font-weight: bold;
        margin-bottom: 10px;
    }
    .player-box {
        background: rgba(0, 0, 0, 0.3);
        padding: 15px;
        border-radius: 12px;
        margin-bottom: 15px;
        border: 1px solid rgba(255, 255, 255, 0.05);
        transition: all 0.3s;
    }
    .player-info {
        display: flex;
        justify-content: space-between;
        font-size: 14px;
        color: #e0e0e0;
        margin-bottom: 10px;
        border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        padding-bottom: 5px;
    }
    .chip-count { color: #ffcc00; font-weight: bold; }
    .bet-count { color: #ff7f50; font-weight: bold; }
    .bj-hand-flex {
        display: flex;
        gap: 12px;
        min-height: 100px;
        flex-wrap: wrap;
    }
    .bj-hand-flex .card {
        position: relative;
        left: auto;
        top: auto;
    }
    .bj-controls {
        display: flex;
        justify-content: center;
        gap: 20px;
        margin-top: 20px;
    }
    .btn-action {
        background: linear-gradient(135deg, #42a5f5, #1e88e5);
        color: white;
        border: none;
        padding: 12px 30px;
        border-radius: 10px;
        font-size: 16px;
        font-weight: bold;
        cursor: pointer;
        box-shadow: 0 4px 8px rgba(0,0,0,0.2);
        transition: background 0.2s, transform 0.2s;
    }
    .btn-action:hover {
        transform: translateY(-2px);
        background: linear-gradient(135deg, #64b5f6, #2196f3);
    }
    .turn-indicator {
        border: 2px solid #ffcc00 !important;
        background: rgba(179, 135, 40, 0.1) !important;
    }
    .bet-input-container {
        display: flex;
        align-items: center;
        gap: 5px;
    }
    .bet-input {
        width: 100px;
        padding: 6px 10px;
        font-size: 15px;
        font-weight: bold;
        border-radius: 6px;
        border: 1px solid rgba(255, 255, 255, 0.2);
        background: rgba(0, 0, 0, 0.5);
        color: #ffcc00;
        text-align: right;
    }
    .bet-input:focus {
        border-color: #ffa500;
        outline: none;
    }
</style>
</head>
<body>
	<h1 class="logo-casino">BLACKJACK</h1> <!-- 【修正】閉じタグを修正 -->
		<div class="bj-giveup-wrap">
			<form action="${pageContext.request.contextPath}/BlackjackServlet" method="POST" style="margin: 0;">
				<!-- サーブレット側で中断を検知するためのパラメータ（値はお使いの設計に合わせて調整してください） -->
				<input type="hidden" name="action" value="giveup">
				<button type="submit" class="btn-giveup-top">ゲームを途中でやめる</button>
			</form>
		</div>
		<div class="game-container">
			<div class="column-header" style="font-size: 16px; text-align: center; margin-bottom: 20px;">
				ROUND: ${BlackjackSession.currentRound} / ${BlackjackSession.maxRounds}
			</div>
			<c:choose>
				<c:when test="${empty BlackjackSession.userCard or empty BlackjackSession.userCard.get(0)}">
					<h2>賭け金（ベット）の入力</h2>
					<p style="color: #e0e0e0; font-size: 14px; margin-bottom: 25px; text-align: center;">
						現在の所持チップの範囲内で、このラウンドの賭け金を入力してください。
					</p>
					<form action="BlackjackServlet" method="post" style="width: 100%;">
						<input type="hidden" name="action" value="bet">
						<c:forEach var="i" begin="0" end="${BlackjackSession.userCount - 1}">
							<div class="player-box" style="display: flex; justify-content: space-between; align-items: center;">
								<div class="bet-label" style="text-align: left;">
									<span style="font-size: 16px; font-weight: bold;">
										<c:choose>
											<c:when test="${i == 0}">
												<c:out value="${sessionScope.loginUser.userName}" default="プレイヤー 1" />
											</c:when>
											<c:otherwise>
												プレイヤー ${i + 1}
											</c:otherwise>
										</c:choose>
									</span>
									<span style="display: block; font-size: 12px; color: #ffcc00; margin-top: 4px;">
										所持チップ: <fmt:formatNumber value="${BlackjackSession.userChips.get(i)}" pattern="#,###"/> 枚
									</span>
								</div>
								<div class="bet-input-container">
									<c:choose>
										<c:when test="${BlackjackSession.userChips.get(i) <= 0}">
											<!-- チップが0枚の人は「破産」と表示し、フォームからは「0」を送信してスキップさせる -->
											<span style="color: #ff4444; font-weight: bold; margin-right: 10px;">破産（脱落）</span>
											<input type="hidden" name="betAmount" value="0">
										</c:when>
										<c:otherwise>
											<!-- チップが残っている人は通常通り入力（最低1枚〜最大所持数まで制限） -->
											<input type="number" name="betAmount" class="bet-input" 
											   	value="100" min="1" max="${BlackjackSession.userChips.get(i)}" required>
											<span style="font-size: 14px; color: #e0e0e0;">枚</span>
										</c:otherwise>
									</c:choose>
								</div>
							</div>
						</c:forEach>
						<div style="text-align: center; margin-top: 25px;">
							<button type="submit" class="btn-start" style="max-width: 300px;">カードを配る（ディール）</button>
						</div>
					</form>
				</c:when>
				<c:otherwise>
					<div class="top-area" style="display: flex; flex-direction: column; align-items: center; justify-content: center; width: 100%;">
						<div class="bj-score" style="text-align: center; margin-bottom: 10px;">
							ディーラーの合計点: 
							<c:choose>
								<c:when test="${BlackjackSession.currentUserIndex == BlackjackSession.userCount}">
									${BlackjackSession.calculateScore(BlackjackSession.CPUCard)} 点
								</c:when>
								<c:otherwise>
									?? 点 (勝負後に公開)
								</c:otherwise>
							</c:choose>
						</div>
						<!-- ★justify-content: center を追加してカードを中央寄せに -->
						<div class="bj-hand-flex" style="display: flex; justify-content: center; gap: 5px; width: 100%;">
							<c:forEach var="card" items="${BlackjackSession.CPUCard}">
							 	<c:choose>
									<c:when test="${!card.state}">
										<div class="card">
											<img src="images/cardUra.png" alt="裏面" draggable="false">
										</div>
									</c:when>
									<c:otherwise>
										<div class="card ${card.red ? 'red-card' : 'black-card'}">
											<img src="images/${card.suit}${card.number}.png" alt="${card.suit} ${card.number}" draggable="false">
										</div>
									</c:otherwise>
								</c:choose>
							</c:forEach>
						</div>
					</div>
					<div style="margin: 20px 0 10px 0;" class="column-header">プレイヤーたちの手札</div>
					<div class="players-container" style="display: flex; justify-content: center; gap: 20px; flex-wrap: wrap; width: 100%;">
						<c:forEach var="i" begin="0" end="${BlackjackSession.userCount - 1}">
							<div class="player-box ${BlackjackSession.currentUserIndex == i ? 'turn-indicator' : ''}" 
								style="flex: 1; min-width: 200px; max-width: 300px; display: flex; flex-direction: column; align-items: center; gap: 12px; padding: 15px; box-sizing: border-box; position: relative;">
								<!-- 1. プレイヤー名 -->
								<div class="player-name" style="font-size: 16px; font-weight: bold; text-align: center;">
									<c:choose>
										<c:when test="${i == 0}">
											<c:out value="${sessionScope.loginUser.userName}" default="プレイヤー 1" />
										</c:when>
										<c:otherwise>
											プレイヤー ${i + 1}
										</c:otherwise>
									</c:choose>
									<c:if test="${BlackjackSession.currentUserIndex == i}">
										<div style="color: #ffcc00; font-size: 12px; margin-top: 4px;">★ あなたのターン</div>
									</c:if>
								</div>
								<!-- 2. 手札（カード画像） -->
								<div class="bj-hand-flex" style="display: flex; justify-content: center; gap: 5px; min-height: 100px;">
									<c:forEach var="card" items="${BlackjackSession.userCard.get(i)}">
										<div class="card ${card.red ? 'red-card' : 'black-card'}">
											<img src="images/${card.suit}${card.number}.png" alt="${card.suit} ${card.number}" draggable="false">
										</div>
									</c:forEach>
								</div>
								<!-- ★追加：ラウンド終了時の勝敗表示ロジック -->
								<c:set var="pScore" value="${BlackjackSession.calculateScore(BlackjackSession.userCard.get(i))}" />
								<c:choose>
									<%-- 1. プレイヤー自身がすでにバーストしている場合（ディーラーの引きを待たずに即LOSE表示） --%>
									<c:when test="${pScore > 21}">
										<div class="result-badge" style="font-size: 16px; font-weight: bold; padding: 4px 12px; border-radius: 4px; text-align: center; margin-top: 5px; width: 80%;">
											<span style="color: #ff4444; background-color: rgba(255, 68, 68, 0.2); display: block; padding: 4px;">LOSE (バースト)</span>
										</div>
									</c:when>
									<%-- 2. プレイヤーは生存しているが、ディーラーがまだカードを引いている最中の場合（結果は隠す） --%>
									<c:when test="${BlackjackSession.currentUserIndex == BlackjackSession.userCount && !BlackjackSession.isCPUTurnFinished()}">
										<div class="loading-box" style="font-size: 14px; color: #a0a0a0; margin-top: 5px; font-style: italic;">
											<p>ディーラーのドローを待っています...</p>
										</div>
									</c:when>
									<%-- 3. ディーラーが完全に引き終えた場合（最終的な勝敗バッジを表示！） --%>
									<c:when test="${BlackjackSession.isCPUTurnFinished()}">
										<c:set var="dScore" value="${BlackjackSession.calculateScore(BlackjackSession.CPUCard)}" />
										<div class="result-badge" style="font-size: 16px; font-weight: bold; padding: 4px 12px; border-radius: 4px; text-align: center; margin-top: 5px; width: 80%;">
											<c:choose>
												<%-- ディーラーがバースト、またはプレイヤーの方が点数が高い --%>
												<c:when test="${dScore > 21 || pScore > dScore}">
												<span style="color: #ffcc00; background-color: rgba(255, 204, 0, 0.2); display: block; padding: 4px;">WIN! 🎉</span>
												</c:when>
												<%-- ディーラーと引き分け --%>
												<c:when test="${pScore == dScore}">
												<span style="color: #a0a0a0; background-color: rgba(160, 160, 160, 0.2); display: block; padding: 4px;">PUSH (引き分け)</span>
												</c:when>
												<%-- それ以外（ディーラーの方が点数が高い） --%>
												<c:otherwise>
												<span style="color: #ff4444; background-color: rgba(255, 68, 68, 0.2); display: block; padding: 4px;">LOSE...</span>
											</c:otherwise>
											</c:choose>
										</div>
									</c:when>
								</c:choose>
								<!-- 3. ステータス情報 -->
								<div class="player-status-vertical" style="display: flex; flex-direction: column; align-items: center; gap: 6px; font-size: 14px; width: 100%; border-top: 1px solid rgba(255,255,255,0.1); padding-top: 10px;">
									<div class="bj-score" style="margin: 0; font-weight: bold; color: #fff;">
				    					合計: ${BlackjackSession.calculateScore(BlackjackSession.userCard.get(i))} 点
									</div>
									<div style="color: #ff4444;">
										賭け金: <span class="bet-count" style="font-weight: bold;"><fmt:formatNumber value="${BlackjackSession.userBets.get(i)}" pattern="#,###"/></span> 枚
									</div>
									<div style="color: #ffcc00;">
										所持チップ: <span class="chip-count" style="font-weight: bold;"><fmt:formatNumber value="${BlackjackSession.userChips.get(i)}" pattern="#,###"/></span> 枚
									</div>
								</div>
							</div>
						</c:forEach>
    				</div>
					<div class="control-area">
						<c:if test="${BlackjackSession.currentUserIndex < BlackjackSession.userCount}">
 							<div class="bj-controls">
								<form action="BlackjackServlet" method="post">
									<input type="hidden" name="action" value="hit">
									<button type="submit" class="btn-action">ヒット (カードを引く)</button>
								</form>
								<form action="BlackjackServlet" method="post">
									<input type="hidden" name="action" value="stand">
									<button type="submit" class="btn-action" style="background: linear-gradient(135deg, #4caf50, #43a047);">スタンド (勝負する)</button>
								</form>
							</div>
						</c:if>
						<c:if test="${BlackjackSession.currentUserIndex == BlackjackSession.userCount}">
							<div class="bj-controls" style="flex-direction: column; align-items: center; gap: 10px;">
							<div style="color: #ffcc00; font-weight: bold; font-size: 18px; margin-bottom: 10px;">
									ラウンド終了！結果が精算されました。
								</div>
								<form action="BlackjackServlet" method="post">
									<input type="hidden" name="action" value="next">
									<button type="submit" class="btn-start" style="width: 250px;">次のラウンドへ</button>
								</form>
							</div>
						</c:if>
					</div>
				</c:otherwise>
            </c:choose>
		</div>
		<!-- 1. 画面の右下に常駐するヘルプボタン -->
		<button id="ruleBtn" style="position: fixed; bottom: 20px; right: 20px; width: 50px; height: 50px; border-radius: 50%; background-color: #f0ad4e; color: white; border: none; font-size: 24px; font-weight: bold; cursor: pointer; box-shadow: 0 4px 6px rgba(0,0,0,0.3); z-index: 1000;">
			？
		</button>
		<!-- 2. ルールを表示するポップアップ（初期状態は非表示） -->
		<div id="ruleModal" style="display: none; position: fixed; z-index: 1001; left: 0; top: 0; width: 100%; height: 100%; background-color: rgba(0,0,0,0.6); align-items: center; justify-content: center;">
			<div style="background-color: white; color: #333; padding: 25px; border-radius: 10px; width: 85%; max-width: 500px; max-height: 80%; overflow-y: auto; box-shadow: 0 5px 15px rgba(0,0,0,0.5); position: relative; font-family: sans-serif;">        
				<!-- 閉じるボタン -->
				<span id="closeBtn" style="position: absolute; top: 10px; right: 15px; color: #aaa; font-size: 28px; font-weight: bold; cursor: pointer;">&times;</span>
			<h2 style="margin-top: 0; color: #0288d1; border-bottom: 2px solid #0288d1; padding-bottom: 5px;">🃏 ブラックジャックのルール</h2>
			<div style="line-height: 1.6; font-size: 14px;">
				<p><strong>【目的】</strong><br>ディーラー（CPU）より<strong>手札の合計点数を「21点」に近づける</strong>ゲームです。ただし、21点を超えると自動的に負け（バースト）になります。</p>
				<p><strong>【カードの数え方】</strong><br>
					・<strong>2 〜 10</strong>：数字の通り（そのまま）<br>
					・<strong>J, Q, K</strong>：すべて「<strong>10点</strong>」として計算<br>
					・<strong>A (エース)</strong>：状況に応じて「<strong>1点</strong>」または「<strong>11点</strong>」の都合の良い方として計算
				</p>
				<p><strong>【プレイヤーの行動】</strong><br>
					・<strong>ヒット</strong>：山札からカードを1枚引きます。<br>
					・<strong>スタンド</strong>：カードを引くのをやめ、その点数で勝負します。
				</p>
				<p><strong>【ディーラー（CPU）のルール】</strong><br>プレイヤー全員の行動が終わった後、ディーラーは手札の合計点が<strong>「17点以上」になるまで強制的にカードを引き続けます。</strong></p>
			 	<p><strong>【勝敗と配当】</strong><br>
					・ディーラーより21点に近ければ<strong>勝ち（賭け金が2倍に）</strong><br>
					・最初から21点（Aと10点札）なら<strong>ブラックジャック（賭け金が3倍に！）</strong><br>
					・途中でチップが尽きてしまったプレイヤーは<strong>その時点で破産（脱落）</strong>となります。
				</p>
			</div>
			<button id="closeModalBtn" style="margin-top: 15px; width: 100%; padding: 10px; background-color: #0288d1; color: white; border: none; border-radius: 5px; cursor: pointer; font-weight: bold;">
				閉じる
			</button>
			</div>
		</div>
		<!-- 3. ポップアップを制御するJavaScript -->
		<script>
			const modal = document.getElementById("ruleModal");
			const btn = document.getElementById("ruleBtn");
			const closeSpan = document.getElementById("closeBtn");
			const closeBtn = document.getElementById("closeModalBtn"); // c を補完しました
			// ボタンを押したら表示（フレックス配置で中央寄せ）
			btn.onclick = function() {
				modal.style.display = "flex";
			}
			// ×ボタン、または閉じるボタンを押したら非表示
			closeSpan.onclick = function() { modal.style.display = "none"; }
			closeBtn.onclick = function() { modal.style.display = "none"; }
			// ポップアップの外側の黒い背景をクリックしても閉じるようにする
			window.onclick = function(event) {
				if (event.target == modal) {
					modal.style.display = "none";
				}
			}
		</script>
		<script>
			window.addEventListener("DOMContentLoaded", () => {
				// Javaの変数をJavaScriptに渡す
				const currentUserIndex = ${BlackjackSession.currentUserIndex};
				const userCount = ${BlackjackSession.userCount};
				const cpuScore = ${BlackjackSession.calculateScore(BlackjackSession.CPUCard)};
				// 全プレイヤーのターンが終了し、かつディーラーがまだ引き終わっていない（17未満）の場合
	 			if (currentUserIndex === userCount && cpuScore < 17) {
	       			// 1秒（1000ミリ秒）ごとにディーラーのドロー処理を呼び出すタイマー
					const timerId = setInterval(() => {
						// サーブレットに非同期（Ajax）で1枚引くようリクエスト
						fetch("BlackjackServlet", {
						method: "POST",
						headers: { "Content-Type": "application/x-www-form-urlencoded" },
						body: "action=cpuDraw"
					})
					.then(response => response.text())
					.then(isFinished => {
						// 1枚引いた状態の画面を表示するためにリロード
						window.location.reload();
						// サーブレット側から「true（終了）」が返ってきたらタイマー停止
						if (isFinished === "true") {
							clearInterval(timerId);
						}
					});
				}, 1000); // 1秒間隔
			}
		});
	</script>
</body>
</html>