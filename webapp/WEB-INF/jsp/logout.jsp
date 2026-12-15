<%@ page contentType="text/html;charset=UTF-8" language="java"%>
<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>ログアウト - TANAKAの遊び大全</title>
<!-- Google Fontsからロゴ用のフォントを読み込む -->
<link href="https://googleapis.com" rel="stylesheet">

<style>
body {
	margin: 0;
	padding: 0;
	background-color: #1b4d3e;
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
	position: absolute; /* 画面に対して絶対配置 */
	top: 20px; /* 上端からの隙間 */
	left: 30px; /* 左端からの隙間（下のコイン画像とラインを合わせる） */
	z-index: 9999;
	font-family: 'Cinzel', serif;
	font-size: 2.2rem; /* 左上に収まるよう調整(3rem → 2.2rem) */
	font-weight: 700;
	letter-spacing: 3px;
	margin: 0;
	text-align: left;
	background: linear-gradient(45deg, #B38728 23%, #FBF5B7 38%, #DAA520 56%, #AA771C
		86%);
	-webkit-background-clip: text;
	-webkit-text-fill-color: transparent;
	filter: drop-shadow(2px 2px 3px rgba(0, 0, 0, 0.5));
}

/* 枠を撤去した中身の並び替え用エリア*/
.logout-content-area {
	width: 90%;
	max-width: 400px;
	text-align: center;
	margin-top: 50px;
}

/* メッセージ表示エリア：「ログアウトしました！」を大きく強調 */
.logout-message {
	font-size: 26px;
	color: #b2f2bb;
	margin-bottom: 45px;
	font-weight: bold;
	letter-spacing: 1px;
	line-height: 1.7;
	text-shadow: 0 4px 8px rgba(0, 0, 0, 0.6);
}
/* 「またのお越しを〜」の文字だけを小さく指定するCSS */
.logout-sub-message {
	display: block; /* 綺麗に改行させるための命令 */
	font-size: 20px; /* 小さくて控えめなサイズ */
	color: #a4b3c6; /* 少しトーンを落とした薄いグレー */
	font-weight: normal; /* 文字の太さ細め */
	margin-top: 10px; /* 上の大きな文字とのスキマ */
}
/* ログイン画面に戻るボタン */
.return-btn {
	display: block;
	width: 100%;
	background: linear-gradient(135deg, #ffa500, #ff7f50);
	color: #1a1a1a;
	border: none;
	padding: 18px; /* ボタンを押しやすく少し厚めに */
	font-size: 16px;
	font-weight: bold;
	border-radius: 12px;
	cursor: pointer;
	box-shadow: 0 6px 15px rgba(0, 0, 0, 0.4);
	transition: transform 0.2s, box-shadow 0.2s, background 0.2s;
	text-decoration: none;
	box-sizing: border-box;
	letter-spacing: 1px;
}

.return-btn:hover {
	transform: translateY(-3px);
	box-shadow: 0 10px 20px rgba(0, 0, 0, 0.5);
	background: linear-gradient(135deg, #ffb326, #ff9066);
}

.return-btn:active {
	transform: translateY(-1px);
}

/* 画面左下に常に固定する画像エリア */
.fixed-coin-wallet {
	position: fixed;
	bottom: 30px;
	left: 30px;
	z-index: 9999;
	width: 450px;
	height: 270px;
	background-image:
		url('${pageContext.request.contextPath}/images/coins.png');
	background-size: contain;
	background-repeat: no-repeat;
	background-position: bottom left;
}
</style>
</head>
<body>

	<!-- タイトルロゴ -->
	<h1 class="logo-casino">TANAKAの遊び大全</h1>

	<div class="logout-content-area">
		<!-- メッセージ -->
		<div class="logout-message">
			ログアウトしました！<br> <span class="logout-sub-message">またのお越しをお待ちしております</span>
		</div>

		<!-- ログイン画面へ戻る遷移ボタン -->
		<a href="index.jsp" class="return-btn">ログイン画面に戻る</a>
	</div>

	<!-- 画面左下のコイン画像エリア -->
	<div class="fixed-coin-wallet"></div>

</body>
</html>