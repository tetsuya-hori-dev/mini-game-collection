<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<!DOCTYPE html>

<html lang="ja">


<head>

<meta charset="UTF-8">

<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>ライアーズダイス - メニュー</title>


<!--
    ライアーズダイス用CSS
-->
<link rel="stylesheet"
	href="${pageContext.request.contextPath}/css/liarsDice.css">

</head>



<body>


	<!-- =========================
     カジノ風ヘッダー
     ========================= -->
	<div class="header-container">

		<h1 class="logo-casino">LIAR'S DICE</h1>

	</div>



	<!-- =========================
     メインレイアウト
     ========================= -->
	<div class="game-main-layout">


		<div class="game-container" style="max-width: 500px;">


			<!-- タイトル -->
			<h2 class="area-title">Game Setup</h2>


			<!-- 説明文 -->
			<p style="color: #FBF5B7; margin-bottom: 20px; font-weight: bold;">

				ダイスを使ったブラフゲームへようこそ</p>



			<!-- =========================
             ゲーム開始フォーム
             =========================

             ゲーム開始ボタンを押すと
             LiarsDiceServletへPOST送信する
        -->
			<form action="${pageContext.request.contextPath}/LiarsDiceServlet"
				method="post" class="bid-panel"
				style="width: 100%; box-sizing: border-box;">


				<!--
                LiarsDiceServlet側で

                action=start

                として判定するための値
            -->
				<input type="hidden" name="action" value="start">



				<!-- =========================
                 CPU人数選択
                 ========================= -->
				<div class="bid-controls" style="flex-direction: column; gap: 10px;">


					<label for="cpuCount" style="color: #ffd700; font-size: 16px;">

						対戦するCPUの数 </label> <select name="cpuCount" id="cpuCount" class="bid-input"
						style="width: 150px;">


						<option value="1">1 人</option>


						<option value="2" selected>2 人</option>


						<option value="3">3 人</option>


						<option value="4">4 人</option>


						<option value="5">5 人</option>


					</select>


				</div>



				<!-- =========================
                 ゲーム開始ボタン
                 ========================= -->
				<div class="action-area">


					<button type="submit" class="btn-game btn-primary">

						ゲーム開始 (Start)</button>


				</div>


			</form>


		</div>


	</div>


</body>

</html>