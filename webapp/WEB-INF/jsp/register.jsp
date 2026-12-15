<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<%@ page import="model.User"%>
<%
// サーブレット側でエラーが起きて戻ってきた時のエラーメッセージたち
String userNameError = (String) request.getAttribute("userNameError");
String passwordError = (String) request.getAttribute("passwordError");
String errorMessage = (String) request.getAttribute("errorMessage");
%>

<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>新規登録 - TANAKAの遊び大全</title>
<style>
body {
	margin: 0;
	padding: 0;
	background-color: #1b4d3e; /* カジノ風のディープグリーン */
	font-family: 'Helvetica Neue', Arial, sans-serif;
	color: white;
	height: 100vh;
	display: flex;
	flex-direction: column;
	justify-content: center;
	align-items: center;
	overflow: hidden;
	position: relative;
}

.logo-casino {
	font-family: 'Cinzel', serif;
	font-size: 3rem; /* ログイン画面用に少しだけ大きく調整 */
	font-weight: 700;
	letter-spacing: 4px;
	margin-top: 0;
	margin-bottom: 30px;
	text-align: center;
	/* 文字色を透明にし、背景の金色グラデーションで文字をくり抜く */
	background: linear-gradient(45deg, #B38728 23%, #FBF5B7 38%, #DAA520 56%, #AA771C
		86%);
	-webkit-background-clip: text;
	-webkit-text-fill-color: transparent;
	/* 文字の輪郭をくっきりさせる薄い影 */
	filter: drop-shadow(2px 2px 3px rgba(0, 0, 0, 0.5));
}

/* 中央のログインボックス（メインメニューのmenu-containerと統一） */
.login-container {
	background: rgba(0, 0, 0, 0.25);
	padding: 55px 55px; /* メインメニューと同じゆったりした余白 */
	border-radius: 20px;
	backdrop-filter: blur(8px);
	box-shadow: 0 12px 40px rgba(0, 0, 0, 0.35);
	border: 1px solid rgba(255, 255, 255, 0.1);
	width: 90%;
	max-width: 455px; /* フォーム用にスリムに制限 */
	box-sizing: border-box;
}

/* ログインボックスのタイトル */
.login-subtitle {
	font-size: 22px;
	color: #b2f2bb;
	margin-bottom: 35px;
	text-align: center;
	font-weight: bold;
	letter-spacing: 1px;
	text-shadow: 0 2px 4px rgba(0, 0, 0, 0.3);
}

/* 入力フォームのグループ */
.input-group {
	margin-bottom: 25px;
	text-align: left;
}

.input-group label {
	display: block;
	font-size: 14px;
	font-weight: bold;
	margin-bottom: 8px;
	color: #e0e0e0;
	letter-spacing: 0.5px;
}

/* 入力エリアのスタイリング */
.form-control {
	width: 100%;
	padding: 14px 16px;
	font-size: 16px;
	background-color: rgba(20, 26, 24, 0.8);
	border: 1px solid rgba(255, 255, 255, 0.2);
	border-radius: 10px;
	color: white;
	box-sizing: border-box;
	transition: border-color 0.2s, box-shadow 0.2s;
}

.form-control:focus {
	outline: none;
	border-color: #ffa500; /* フォーカス時はボタンと同系のオレンジ */
	box-shadow: 0 0 8px rgba(255, 165, 0, 0.4);
}

/* ログインボタン */
.login-btn {
	width: 100%;
	background: linear-gradient(135deg, #ffa500, #ff7f50);
	color: #1a1a1a;
	border: none;
	padding: 16px;
	font-size: 18px;
	font-weight: bold;
	border-radius: 12px;
	cursor: pointer;
	box-shadow: 0 6px 12px rgba(0, 0, 0, 0.25);
	transition: transform 0.2s, box-shadow 0.2s, background 0.2s;
	margin-top: 15px;
	margin-bottom: 30px;
	letter-spacing: 2px;
}

.login-btn:hover {
	transform: translateY(-3px);
	box-shadow: 0 10px 20px rgba(0, 0, 0, 0.4);
	background: linear-gradient(135deg, #ffb326, #ff9066);
}

.login-btn:active {
	transform: translateY(-1px);
}

/* ボックス下方の「新規登録はこちら」リンク */
.signup-redirect {
	text-align: center;
	font-size: 14px;
	color: #eceff1;
	border-top: 1px solid rgba(255, 255, 255, 0.1);
	padding-top: 20px;
}

.signup-link {
	color: #ffa500; /* オレンジのアクセントカラー */
	text-decoration: none;
	font-weight: bold;
	margin-left: 5px;
	transition: color 0.2s, text-decoration 0.2s;
}

.signup-link:hover {
	color: #ffb326;
	text-decoration: underline;
}

.side-coin {
	position: fixed;
	bottom: 0; /* 画面の最下部 */
	width: 240px; /* 画像の横幅*/
	height: auto;
	z-index: 1; /* ログインボックスより背面に配置 */
	pointer-events: none; /* 画像のクリックを無効化し、背後の操作を邪魔しない */
}

/* 左側の配置 */
.coin-left {
	left: 10px;
}

/* 右側の配置 */
.coin-right {
	right: 10px;
	transform: scaleX(-1); /* 右側は反転させて対称に */
}

/* ログインボックスが画像より前面にくるように設定 */
.login-container {
	position: relative;
	z-index: 10;
}

.bg-dice {
	position: fixed;
	top: -50px; /* 画面の上端より外側からスタート */
	font-size: 2rem;
	z-index: 1; /* 背景として機能させる */
	pointer-events: none; /* クリック操作を邪魔しない */
	animation: fall linear infinite; /* 一定の速度で無限ループ */
}

/* 落下アニメーションの定義 */
@keyframes fall {
	0% {
		top: -50px;
		transform: translateX(0) rotate(0deg);
		opacity: 1;
	}
	90% {
		opacity: 1; /* 地面の手前まではくっきり表示 */
	}
	100% {
		top: 105vh; /* 画面の一番下まで落ちる */
		transform: translateX(30px) rotate(360deg); /* 落ちながら少し右に揺れつつ回転 */
		opacity: 0; /* 画面最下部で自然に消える */
	}
}

/*コインの降る位置・スピード・タイミング設定 */
.dice1 {
	left: 5%;
	animation-duration: 4.5s;
	animation-delay: 0s;
	font-size: 1.8rem;
}

.dice2 {
	left: 15%;
	animation-duration: 6.0s;
	animation-delay: 1.5s;
	font-size: 2.5rem;
}

.dice3 {
	left: 25%;
	animation-duration: 5.2s;
	animation-delay: 0.5s;
	font-size: 1.5rem;
}

.dice4 {
	left: 35%;
	animation-duration: 4.8s;
	animation-delay: 2.2s;
	font-size: 2.2rem;
}

.dice5 {
	left: 45%;
	animation-duration: 6.5s;
	animation-delay: 1.0s;
	font-size: 1.7rem;
}

.dice6 {
	left: 55%;
	animation-duration: 5.0s;
	animation-delay: 3.0s;
	font-size: 2.4rem;
}

.dice7 {
	left: 65%;
	animation-duration: 4.2s;
	animation-delay: 0.2s;
	font-size: 1.6rem;
}

.dice8 {
	left: 73%;
	animation-duration: 5.8s;
	animation-delay: 1.8s;
	font-size: 2.0rem;
}

.dice9 {
	left: 82%;
	animation-duration: 4.7s;
	animation-delay: 2.5s;
	font-size: 1.4rem;
}

.dice10 {
	left: 90%;
	animation-duration: 6.2s;
	animation-delay: 0.8s;
	font-size: 2.6rem;
}

.dice11 {
	left: 50%;
	animation-duration: 5.5s;
	animation-delay: 3.5s;
	font-size: 1.9rem;
}

.dice12 {
	left: 20%;
	animation-duration: 4.0s;
	animation-delay: 4.0s;
	font-size: 2.1rem;
}

.avatar-selector {
	display: flex;
	justify-content: space-between;
	gap: 12px;
	margin-top: 5px;
	margin-bottom: 15px;
}

/* 各アイコンの枠組み */
.avatar-item {
	flex: 1;
	text-align: center;
	cursor: pointer;
	position: relative;
}

/* ラジオボタン本体は画面上から完全に隠す */
.avatar-item input[type="radio"] {
	display: none;
}

/* アイコン画像の基本スタイル（綺麗な正円にする） */
.avatar-item img {
	width: 60px; /* 画像の幅 */
	height: 60px; /* 画像の高さ */
	border-radius: 50%; /* まんまるにする設定 */
	object-fit: cover; /* 縦横比が崩れるのを防ぐ */
	border: 2px solid rgba(255, 255, 255, 0.2); /* うっすらした白い枠線 */
	transition: all 0.3s ease; /* アニメーションを滑らかにする */
	background-color: #2a2a2a; /* 背景色*/
}

/* マウスを乗せた（ホバー）時のエフェクト */
.avatar-item:hover img {
	border-color: #dfac6c; /* 枠線がゴールドに変化 */
	transform: scale(1.05); /* わずかに大きくする */
}

/* ラジオボタンが選択された時のゴールド発光エフェクト */
.avatar-item input[type="radio"]:checked+img {
	border-color: #ffa500; /* 枠線を鮮やかなオレンジゴールドに */
	box-shadow: 0 0 15px rgba(255, 165, 0, 0.7); /* 周りを光らせる */
	transform: scale(1.1); /* 選択中だと分かるように一回り大きく*/
}
</style>
</head>

<body>
	<div class="bg-dice dice1">🪙</div>
	<div class="bg-dice dice2">🪙</div>
	<div class="bg-dice dice3">🪙</div>
	<div class="bg-dice dice4">🪙</div>
	<div class="bg-dice dice5">🪙</div>
	<div class="bg-dice dice6">🪙</div>
	<div class="bg-dice dice7">🪙</div>
	<div class="bg-dice dice8">🪙</div>
	<div class="bg-dice dice9">🪙</div>
	<div class="bg-dice dice10">🪙</div>
	<div class="bg-dice dice11">🪙</div>
	<div class="bg-dice dice12">🪙</div>

	<img src="images/muchCoins.png" alt="Coins Left"
		class="side-coin coin-left">
	<img src="images/muchCoins.png" alt="Coins Right"
		class="side-coin coin-right">
	<!-- 金色グラデーションのタイトルロゴ -->
	<h1 class="logo-casino">TANAKAの遊び大全</h1>

	<!-- 中央：ログインボックス -->
	<div class="login-container">
		<div class="login-subtitle">新規登録</div>

		<!-- ログイン認証処理を行うサーブレットへPOST送信(リクエストパラメータとして送信 -->
		<form action="RegisterServlet" method="POST">
			<div class="input-group">
				<label style="display: block; margin-bottom: 10px;">プロフィールアイコン</label>
				<div class="avatar-selector">
					<!-- アイコン1（初期選択状態：checked） -->
					<label class="avatar-item"> <input type="radio"
						name="icon_id" value="typhoon" checked required>
						<img src="images/typhoon.png" alt="Icon 1">
					</label>
					<!-- アイコン2 -->
					<label class="avatar-item"> <input type="radio"
						name="icon_id" value="fukurou"> <img
						src="images/fukurou.png" alt="Icon 2">
					</label>
					<!-- アイコン3 -->
					<label class="avatar-item"> <input type="radio"
						name="icon_id" value="schoolboy"> <img
						src="images/schoolboy.png" alt="Icon 3">
					</label>
					<!-- アイコン4 -->
					<label class="avatar-item"> <input type="radio"
						name="icon_id" value="kakuni"> <img
						src="images/kakuni.png" alt="Icon 4">
					</label>
				</div>
			</div>

			<!-- ユーザー名入力 -->
			<div class="input-group">
				<label for="username">ユーザー名</label> <input type="text" id="username"
					name="user_name" class="form-control" required
					placeholder="ユーザー名を入力してください" autocomplete="username">
				<%-- ユーザー名エラーの表示処理を追加 --%>
				<%
				if (userNameError != null) {
				%>
				<div class="error-text"><%=userNameError%></div>
				<%
				}
				%>

			</div>

			<!-- パスワード入力 -->
			<div class="input-group">
				<label for="password">パスワード</label> <input type="password"
					id="password" name="password" class="form-control" required
					placeholder="パスワードを入力してください" autocomplete="current-password">
				<%-- パスワードエラーの表示処理を追加 --%>
				<%
				if (passwordError != null) {
				%>
				<div class="error-text"><%=passwordError%></div>
				<%
				}
				%>

			</div>

			<!-- ログインボタン -->
			<button type="submit" class="login-btn">登録</button>

			<!-- 画面遷移 -->
			<div class="signup-redirect">
				<a href="${pageContext.request.contextPath}/LoginServlet" class="signup-link">ログイン画面へ</a>
			</div>

		</form>
	</div>

</body>
</html>