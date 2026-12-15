<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>ソリティアボード</title>
<link rel="stylesheet" href="css/solitaire.css?v=3">
</head>
<body>
	<div class="game-container">
    	<div style="display: flex !important; justify-content: space-between !important; align-items: center !important; margin-bottom: 15px !important; border-bottom: 1px solid rgba(255,255,255,0.1) !important; padding-bottom: 10px !important; width: 100% !important; box-sizing: border-box !important;">
        	<h1 class="logo-casino" style="margin: 0 !important;">ソリティア</h1>
        	<c:if test="${not solitaireSession.cleared}">
				<form action="SolitaireServlet" method="post" onsubmit="return confirm('本当にゲームを途中で止めますか？（これまでの進行状況は消去されます）');" style="margin: 0 !important; padding: 0 !important;">
					<input type="hidden" name="action" value="giveUp">
					<button type="submit" class="btn-giveup" style="padding: 8px 16px !important; font-size: 14px !important; background-color: #d9534f !important; color: white !important; border: none !important; border-radius: 4px !important; cursor: pointer !important; font-weight: bold !important; box-shadow: 0 2px 4px rgba(0,0,0,0.2) !important; display: inline-block !important;">
						ゲームを途中で止める
					</button>
				</form>
			</c:if>
		</div>
	<!-- 上段エリア（全体の横幅を固定し、各エリアを等間隔に配置） -->
	<div class="top-area" style="display: flex !important; justify-content: space-between !important; align-items: flex-start !important; margin-bottom: 10px !important; padding: 15px !important; width: 100% !important; max-width: 890px !important; margin-left: auto !important; margin-right: auto !important; box-sizing: border-box !important;">
		<!-- 左側：山札・捨て札エリア（ここも中の隙間を固定） -->
		<div style="display: flex !important; gap: 20px !important; align-items: flex-start !important; margin: 0 !important; padding: 0 !important;">
 			<!-- 山札 -->
			<div style="display: flex !important; flex-direction: column !important; align-items: center !important; gap: 5px !important;">
				<span style="color: rgba(255,255,255,0.7) !important; font-size: 12px !important; font-weight: bold !important; display: block !important;">山札</span>
				<form action="SolitaireServlet" method="post" style="display:inline !important; margin: 0 !important; padding: 0 !important;">
				<input type="hidden" name="action" value="drawStock">
					<button type="submit" class="card-slot" style="margin: 0 !important; width: 70px !important; height: 100px !important;">
						<c:choose>
							<c:when test="${not empty solitaireSession.stockPile}">
								<img src="images/cardUra.png" alt="山札" style="width:100% !important; height:100% !important; border-radius:7px !important; object-fit:cover !important;" draggable="false">
							</c:when>
							<c:otherwise>
								<span style="font-size: 24px !important; color: white !important;">↺</span>
							</c:otherwise>
						</c:choose>
					</button>
				</form>
			</div>
			<!-- 捨て札 -->
			<div style="display: flex !important; flex-direction: column !important; align-items: center !important; gap: 5px !important;">
			<span style="color: rgba(255,255,255,0.7) !important; font-size: 12px !important; font-weight: bold !important; display: block !important;">捨て札</span>
				<div class="card-slot" style="margin: 0 !important; width: 70px !important; height: 100px !important;">
					<c:choose>
						<c:when test="${not empty solitaireSession.wastePile}">
							<c:set var="topWaste" value="${solitaireSession.wastePile[solitaireSession.wastePile.size() - 1]}" />
							<div class="card" draggable="true" ondragstart="handleDragStart(event)" data-source="waste" style="width: 70px !important; height: 100px !important; position: absolute !important; top: 0 !important; left: 0 !important;">
								<img src="images/${topWaste.suit}${topWaste.number}.png" alt="${topWaste.suit} ${topWaste.number}" draggable="false" style="width: 100% !important; height: 100% !important; border-radius: 7px !important; object-fit: cover !important;">
							</div>
						</c:when>
						<c:otherwise>
							<span class="empty-slot" style="font-size: 11px !important;">空</span>
						</c:otherwise>
					</c:choose>
				</div>
			</div>
		</div>
		<!-- 右側：組札エリア（4つの組札を「完全に同じ隙間（gap）」で均等に並べる） -->
		<div style="display: flex !important; gap: 20px !important; align-items: flex-start !important; margin: 0 !important; padding: 0 !important;">
			<c:forEach var="entry" items="${solitaireSession.foundation}" varStatus="status">
				<div style="display: flex !important; flex-direction: column !important; align-items: center !important; gap: 5px !important; margin: 0 !important; padding: 0 !important;">
					<span style="color: rgba(255,255,255,0.85) !important; font-size: 22px !important; font-weight: bold !important; display: block !important; line-height: 1 !important; margin-bottom: 2px !important;">
						<c:choose>
							<c:when test="${entry.key == 'HEART'}">♥</c:when>
							<c:when test="${entry.key == 'SPADE'}">♠</c:when>
							<c:when test="${entry.key == 'DIAMOND'}">♦</c:when>
							<c:when test="${entry.key == 'CLUB'}">♣</c:when>
							<c:otherwise>${entry.key}</c:otherwise>
						</c:choose>
					</span>
					<div class="card-slot" style="margin: 0 !important; width: 70px !important; height: 100px !important;" ondragover="allowDrop(event)" ondrop="dropCard(event, 'foundation', ${status.index})">
						<c:choose>
							<c:when test="${not empty entry.value}">
								<c:set var="topFound" value="${entry.value[entry.value.size() - 1]}" />
								<div class="card" draggable="true" ondragstart="handleDragStart(event)" data-source="foundation" data-suit="${entry.key}" style="width: 70px !important; height: 100px !important; position: absolute !important; top: 0 !important; left: 0 !important;">
									<img src="images/${topFound.suit}${topFound.number}.png" alt="${entry.key} ${topFound.number}" draggable="false" style="width: 100% !important; height: 100% !important;">
							</div>
							</c:when>
							<c:otherwise>
								<span class="empty-slot" style="font-size: 11px !important;">A</span>
							</c:otherwise>
						</c:choose>
					</div>
				</div>
			</c:forEach>
		</div>
	</div>
	<c:if test="${solitaireSession.cleared}">
		<div class="game-clear-box" style="text-align: center; margin: 20px;">
			<h1>🎉 GAME CLEAR! 🎉</h1>
			<p>おめでとうございます！</p>
			<p style="font-size: 20px; font-weight: bold; color: #333; background-color: #fff; padding: 10px; border-radius: 5px; display: inline-block;">
				クリアタイム: <fmt:formatNumber value="${solitaireSession.clearTime}" pattern="0.00" /> 秒
			</p>
			<div style="margin-top: 20px;">
				<form action="SolitaireServlet" method="post" style="display: inline; margin-right: 10px;">
					<input type="hidden" name="action" value="reset">
					<button type="submit" style="padding: 10px 20px; font-size: 16px; cursor: pointer;">もう一度遊ぶ</button>
				</form>
				<form action="SolitaireServlet" method="get" style="display: inline;">
					<input type="hidden" name="menu" value="true">
					<button type="submit" style="padding: 10px 20px; font-size: 16px; cursor: pointer;">トップへ戻る</button>
				</form>
			</div>
		</div>
		<script src="https://jsdelivr.net"></script>
		<script>
			var duration = 3 * 1000;
			var animationEnd = Date.now() + duration;
			var defaults = { startVelocity: 30, spread: 360, ticks: 60, zIndex: 999 };
			function randomInRange(min, max) { return Math.random() * (max - min) + min; }
			var interval = setInterval(function() {
				var timeLeft = animationEnd - Date.now();
				if (timeLeft <= 0) { return clearInterval(interval); }
				var particleCount = 50 * (timeLeft / duration);
				confetti(Object.assign({}, defaults, { particleCount, origin: { x: randomInRange(0.1, 0.3), y: Math.random() - 0.2 } }));
				confetti(Object.assign({}, defaults, { particleCount, origin: { x: randomInRange(0.7, 0.9), y: Math.random() - 0.2 } }));
			}, 250);
		</script>
	</c:if>
	<div style="margin: 5px 0 5px 0 !important; text-align: center !important;" class="column-header">場札</div>
	<div class="tableau-area" style="margin-top: 0 !important; padding-top: 10px !important; display: flex !important; justify-content: center !important; gap: 10px !important; width: 100% !important; max-width: 650px !important; margin-left: auto !important; margin-right: auto !important; box-sizing: border-box !important;">
		<c:forEach var="column" items="${solitaireSession.tableau}" varStatus="status">
 			<div class="tableau-column" ondragover="allowDrop(event)" ondrop="dropCard(event, 'tableau', ${status.index})">
			<div class="column-header" style="font-size: 12px !important; color: rgba(255,255,255,0.7) !important; margin-bottom: 5px !important;">列 ${status.index + 1}</div>
				<div class="card-stack">
					<c:choose>
						<c:when test="${not empty column}">
							<c:forEach var="card" items="${column}" varStatus="cardStatus">
								<div class="card ${card.state ? 'face-up' : 'face-down'}" draggable="${card.state}" ondragstart="handleDragStart(event)" data-col="${status.index}" data-index="${cardStatus.index}">
									<c:choose>
										<c:when test="${card.state}">
											<img src="images/${card.suit}${card.number}.png" alt="${card.suit} ${card.number}" draggable="false">
										</c:when>
										<c:otherwise>
											<img src="images/cardUra.png" alt="裏面">
										</c:otherwise>
									</c:choose>
								</div>
							</c:forEach>
						</c:when>
					<c:otherwise>
						<div class="empty-slot" style="position: absolute; top: 0; width: 70px; height: 100px; display: flex; justify-content: center; align-items: center; border: 2px dashed rgba(255,255,255,0.2); border-radius: 8px; font-size: 12px; color: rgba(255,255,255,0.4);">空</div>
							</c:otherwise>
						</c:choose>
					</div>
				</div>
			</c:forEach>
		</div>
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
			<h2 style="margin-top: 0; color: #d9534f; border-bottom: 2px solid #d9534f; padding-bottom: 5px;">🃏 ソリティアのルール</h2>       
			<div style="line-height: 1.6; font-size: 14px;">
				<p><strong>【目的】</strong><br>すべてのカードを右上（組札）に、<strong>AからKまで順番に</strong>並べるゲームです。</p>           
				<p><strong>【場札の移動ルール】</strong><br>場札（下の7列）では、カードの<strong>「数字が1小さく」</strong>かつ<strong>「赤と黒の色が交互」</strong>になるように重ねられます。（例：黒のKの下には、赤のQを置ける）</p>            
				<p><strong>【空の列】</strong><br>場札の列が空になった場合、そこには<strong>「K (13)」</strong>のカード（またはKから始まる束）のみ移動できます。</p>          
				<p><strong>【山札・捨て札】</strong><br>左上の山札をクリックするとカードがめくられ、捨て札に移動します。捨て札の一番上のカードは、場札や組札へ動かすことができます。</p>
				<p><strong>【クリアタイム】</strong><br>クリアタイムは短ければ短いほど良いです。</p>
			</div>  
			<button id="closeModalBtn" style="margin-top: 15px; width: 100%; padding: 10px; background-color: #5cb85c; color: white; border: none; border-radius: 5px; cursor: pointer; font-weight: bold;">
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
		modal.addEventListener("click", function(event) {
			if (event.target == modal) {
				modal.style.display = "none";
			}
		});

		//画面が表示された瞬間にレイアウトを上書きして固定する処理
		window.addEventListener("DOMContentLoaded", function() {
			// 1. 組札エリアの間隔を完全に15px等間隔に固定
			const foundations = document.querySelector(".foundations-area");
			if (foundations) {
				foundations.style.setProperty("display", "flex", "important");
				foundations.style.setProperty("gap", "15px", "important");
				foundations.style.setProperty("justify-content", "flex-start", "important");
				foundations.style.setProperty("align-items", "flex-start", "important");
				// 組札内の「文字＋カードスロット」の縦並びも綺麗に整える
				const children = foundations.children;
				for (let i = 0; i < children.length; i++) {
					children[i].style.setProperty("display", "flex", "important");
					children[i].style.setProperty("flex-direction", "column", "important");
					children[i].style.setProperty("align-items", "center", "important");
				}
			}

			// 2. 上段の余白を縮めて、場札エリアを限界まで上に引き上げる
			const topArea = document.querySelector(".top-area");
			if (topArea) {
				topArea.style.setProperty("margin-bottom", "5px", "important");
				topArea.style.setProperty("padding", "10px", "important");
			}

			const tableauArea = document.querySelector(".tableau-area");
			if (tableauArea) {
				tableauArea.style.setProperty("margin-top", "0", "important");
				tableauArea.style.setProperty("padding-top", "5px", "important");
			}
		});

		function allowDrop(event) {
			event.preventDefault();
		}

		let draggedCardInfo = null;

		function handleDragStart(event) {
			const cardElement = event.target.closest(".card");
			if (cardElement) {
				const dataSource = cardElement.getAttribute("data-source");
				let info = {};
				        
				if (dataSource === "waste") {
					info = { source: "waste" };
				} else if (dataSource === "foundation") {
					const suit = cardElement.getAttribute("data-suit");
					info = { source: "foundation", suit: suit };
				} else {
					const col = cardElement.getAttribute("data-col");
					const index = cardElement.getAttribute("data-index");
					info = { source: "tableau", col: col, index: index };
				}
				event.dataTransfer.setData("text/plain", JSON.stringify(info));
				draggedCardInfo = info;
			}
		}

		function dropCard(event, targetType, targetIndex) {
			event.preventDefault();
			let dataText = event.dataTransfer.getData("text/plain");
			let data = null;
			
			if (dataText) {
				data = JSON.parse(dataText);
			} else if (draggedCardInfo) {
				data = draggedCardInfo;
			}
			
			if (!data || !targetType) {
				draggedCardInfo = null;
				return;
			}
			
			if (data.source === "waste") {
				sendWasteMoveRequest(targetType, targetIndex);
			} else if (data.source === "foundation") {
				if (targetType === "tableau") {
					 sendFoundationMoveRequest(data.suit, targetIndex);
				}
			} else {
				if (data.source === "tableau" && targetType === "tableau" && data.col == targetIndex) {
					draggedCardInfo = null;
					return;
				}
				sendMoveRequest(data.col, data.index, targetType, targetIndex);
			}
			draggedCardInfo = null;
		}

		function safeSubmitForm(form) {
			if (window.event && window.event.dataTransfer) {
				window.event.dataTransfer.clearData();
			}
			document.body.appendChild(form);
			form.submit();
		}

		function sendMoveRequest(fromCol, fromIndex, targetType, targetIndex) {
			const form = document.createElement("form");
			form.action = "SolitaireServlet";
			form.method = "post";
			createHiddenInput(form, "action", "moveCard");
			createHiddenInput(form, "fromCol", fromCol);
			createHiddenInput(form, "fromIndex", fromIndex);
			createHiddenInput(form, "targetType", targetType);
			createHiddenInput(form, "targetIndex", targetIndex);
			safeSubmitForm(form);
		}

		function sendWasteMoveRequest(targetType, targetIndex) {
			const form = document.createElement("form");
			form.action = "SolitaireServlet";
			form.method = "post";
			createHiddenInput(form, "action", "moveWaste");
			createHiddenInput(form, "fromSource", "waste");
			createHiddenInput(form, "targetType", targetType);
			createHiddenInput(form, "targetIndex", targetIndex);
			safeSubmitForm(form);
		}

		// サーブレットが待ち受けている「moveFoundation」アクションを指定
		function sendFoundationMoveRequest(fromSuit, targetIndex) {
			const form = document.createElement("form");
			form.action = "SolitaireServlet";
			form.method = "post";
			createHiddenInput(form, "action", "moveFoundation");
			createHiddenInput(form, "formSuit", fromSuit);
			createHiddenInput(form, "targetIndex", targetIndex);
			createHiddenInput(form, "targetType", "tableau");
			safeSubmitForm(form);
		}

		// input要素を動的に生成する共通関数
		function createHiddenInput(form, name, value) {
			const input = document.createElement("input");
			input.type = "hidden";
			input.name = name;
			input.value = value;
			form.appendChild(input);
		}
	</script>
</body>
</html>