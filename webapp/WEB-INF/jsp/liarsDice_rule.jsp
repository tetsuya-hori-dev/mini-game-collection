<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<!DOCTYPE html>

<html lang="ja">

<head>

<meta charset="UTF-8">

<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>ライアーズダイス - ルール</title>


<style>

/* ========================================
   ページ全体
   ======================================== */
body {
	background-color: #1a1a1a;
	color: #ffffff;
	font-family: 'Helvetica Neue', Arial, sans-serif;
	margin: 0;
	padding: 40px 20px;
	min-height: 100vh;
	display: flex;
	flex-direction: column;
	align-items: center;
	justify-content: center;
	box-sizing: border-box;
	/* 背景画像 */
	background-image: linear-gradient(to top, rgba(26, 26, 26, 0) 90%,
		#1a1a1a 100%),
		linear-gradient(to right, #1a1a1a 0%, rgba(26, 26, 26, 0) 15%,
		rgba(26, 26, 26, 0) 85%, #1a1a1a 100%),
		linear-gradient(rgba(26, 26, 26, 0.05), rgba(26, 26, 26, 0.3)),
		url('${pageContext.request.contextPath}/images/casinoCard.png');
	background-repeat: no-repeat;
	background-position: center bottom;
	background-attachment: fixed;
	background-size: cover;
	scroll-behavior: smooth;
}

/* ========================================
   ルールブック本体
   ======================================== */
.rule-container {
	background: rgba(0, 0, 0, 0.85);
	border: 2px solid #dfac6c;
	border-radius: 12px;
	padding: 35px;
	width: 95%;
	max-width: 850px;
	box-shadow: 0 0 20px rgba(223, 172, 108, 0.3);
	position: relative;
	z-index: 2;
}

/* ========================================
   タイトル
   ======================================== */
.rule-title {
	font-size: 2.15rem;
	color: #fce0ad;
	text-align: center;
	margin-bottom: 30px;
	border-bottom: 2px solid #dfac6c;
	padding-bottom: 10px;
}

/* ========================================
   ルール内容
   ======================================== */
.rule-content-box {
	width: 100%;
	background: rgba(0, 0, 0, 0.4);
	border: 1px solid rgba(223, 172, 108, 0.3);
	border-radius: 8px;
	padding: 30px;
	color: #e0e0e0;
	font-size: 1.2rem;
	line-height: 1.8;
	box-sizing: border-box;
	animation: fadeIn 0.3s ease-out;
}

/* ========================================
   表示アニメーション
   ======================================== */
@
keyframes fadeIn {from { opacity:0;
	transform: translateY(5px);
}

to {
	opacity: 1;
	transform: translateY(0);
}

}

/* ========================================
   見出し
   ======================================== */
.rule-section h3 {
	color: #fce0ad;
	font-size: 1.5rem;
	margin-top: 0;
	margin-bottom: 15px;
	display: flex;
	align-items: center;
}

.rule-section p {
	margin: 0 0 10px 0;
}

.rule-section p:last-child {
	margin-bottom: 0;
}

/* ========================================
   ゲームへ進むボタンのエリア
   ======================================== */
.back-btn-container {
	text-align: center;
	margin-top: 25px;
	padding-top: 20px;
}

/* ========================================
   ゲームへ進むボタン
   ======================================== */
.back-btn {
	display: inline-block;
	width: auto;
	min-width: 200px;
	background: linear-gradient(135deg, #ffa500, #ff7f50);
	color: #1a1a1a !important;
	border: none;
	padding: 16px;
	font-size: 18px;
	font-weight: bold;
	border-radius: 12px;
	cursor: pointer;
	text-decoration: none;
	box-shadow: 0 6px 12px rgba(0, 0, 0, 0.25);
	transition: transform 0.2s, box-shadow 0.2s, background 0.2s;
	margin-top: 15px;
	margin-bottom: 30px;
	letter-spacing: 2px;
	box-sizing: border-box;
	text-align: center;
}

/* ホバー */
.back-btn:hover {
	color: #1a1a1a !important;
	transform: translateY(-2px);
	box-shadow: 0 8px 16px rgba(255, 127, 80, 0.4);
}

/* ========================================
   ページ上部へ戻るボタン
   ======================================== */
.scroll-top-btn {
	position: fixed;
	bottom: 30px;
	right: 30px;
	width: 50px;
	height: 50px;
	background: linear-gradient(135deg, #ffa500, #ff7f50);
	color: #1a1a1a;
	border-radius: 50%;
	display: flex;
	align-items: center;
	justify-content: center;
	font-size: 24px;
	font-weight: bold;
	cursor: pointer;
	box-shadow: 0 4px 10px rgba(0, 0, 0, 0.5);
	z-index: 999;
	opacity: 0;
	pointer-events: none;
	transition: opacity 0.3s, transform 0.2s, box-shadow 0.2s;
	user-select: none;
}

.scroll-top-btn:hover {
	transform: translateY(-3px);
	box-shadow: 0 6px 15px rgba(255, 127, 80, 0.5);
}

/* JavaScriptでshowを付けた場合に表示 */
.scroll-top-btn.show {
	opacity: 1;
	pointer-events: auto;
}
</style>

</head>



<body>


	<!-- ========================================
     ライアーズダイス ルールブック
     ======================================== -->
	<div class="rule-container">


		<!-- タイトル -->
		<div class="rule-title">ライアーズダイス ルールブック</div>



		<!-- ========================================
         ライアーズダイス
         ======================================== -->
		<div class="rule-content-box">


			<div class="rule-section">


				<!-- ========================================
                 見出し
                 ======================================== -->
				<h3>🎲 ライアーズダイスのルール 🎲</h3>



				<!-- ========================================
                 ゲームの目的
                 ======================================== -->
				<h4 style="color: #fce0ad; margin: 20px 0 8px 0; font-size: 1.4rem;">

					🎯 ゲームの目的</h4>


				<p style="margin-bottom: 25px; font-size: 1.25rem;">

					嘘を見抜きながら、 最後までライフを残すこと！</p>



				<!-- ========================================
                 ライフ
                 ======================================== -->
				<h4 style="color: #ff4757; margin: 20px 0 8px 0; font-size: 1.4rem;">

					❤️ ライフ</h4>



				<div
					style="background: rgba(255, 71, 87, 0.05); border: 1px solid rgba(255, 71, 87, 0.3); border-radius: 6px; padding: 20px; line-height: 1.7; font-size: 1.25rem; margin-bottom: 25px;">


					<p style="margin: 0 0 10px 0;">各プレイヤーはゲーム開始時に
						2ライフを持っています。</p>



					<div
						style="font-size: 1.4rem; font-weight: bold; color: #e0e0e0; letter-spacing: 4px; background: rgba(0, 0, 0, 0.2); padding: 10px; border-radius: 4px; text-align: center; margin: 12px 0;">

						『2 → 1 → 0』</div>


					とライフが減少し、 0になった時点でゲームから脱落します。


				</div>



				<!-- ========================================
                 基本ルール
                 ======================================== -->
				<h4 style="color: #fce0ad; margin: 20px 0 8px 0; font-size: 1.4rem;">

					🕹️ 基本のルール</h4>



				<div
					style="padding-left: 0.5rem; line-height: 1.7; font-size: 1.25rem;">


					<p style="margin: 0 0 10px 0;">1. 開始時、
						1人5個ずつサイコロを持っています （ゲーム中、サイコロの数は 常に5個のままです）。</p>



					<p style="margin: 0 0 10px 0;">2.
						全員一斉に5個のサイコロを振ります （自分だけが見える状態になります）。</p>



					<p style="margin: 0 0 10px 0;">3. 1人ずつ
						「〇の目が〇個ある」 と宣言していきます。</p>



					<p style="margin: 0 0 10px 0;">4. 前のプレイヤーよりも、
						個数を増やすか、 同じ個数の場合は数字を大きくして 宣言します。</p>



					<p style="margin: 0 0 10px 0;">5.
						その宣言が嘘だと思ったら、 「ライアボタン」を押して ダウトを宣言します。</p>



					<p style="margin: 0 0 10px 0;">6. ダウトが宣言されたら、
						全員のサイコロをオープンにして 公開します。</p>



					<p style="margin: 0 0 10px 0;">7.
						直前の宣言で指定された数字の 個数を確認します。 宣言された個数以上存在していなかった場合は、 直前に宣言したプレイヤーのライフを
						1つ減らします。</p>



					<p style="margin: 0 0 10px 0;">8. 宣言が正しかった場合は、
						ダウトを宣言したプレイヤーのライフを 1つ減らします。</p>



					<p style="margin: 0;">9. ライフが0になったプレイヤーは
						負けとなり、 最後の一人になるまで続け、 順位をつけます。</p>


				</div>


			</div>


		</div>



		<!-- ========================================
         ゲームへ進む
         ======================================== -->
		<div class="back-btn-container"
			style="border-top: none; padding-top: 0; margin-top: 20px;">


			<!--
            LiarsDiceServletへ移動する。

            LiarsDiceServletのdoGet()で
            liarsDice_menu.jspが表示される。
        -->
			<a href="${pageContext.request.contextPath}/LiarsDiceServlet"
				class="back-btn"> ゲームへ進む </a>


		</div>


	</div>



	<!-- ========================================
     ページ上部へ戻るボタン
     ======================================== -->
	<div id="scrollTopBtn" class="scroll-top-btn" onclick="scrollToTop()">

		▲</div>



	<script>
		/*
		 * ========================================
		 * ページ上部へ戻るボタン
		 * ========================================
		 */

		const scrollTopBtn = document.getElementById("scrollTopBtn");

		window.onscroll = function() {

			/*
			 * 200px以上スクロールした場合に
			 * ▲ボタンを表示する。
			 */
			if (document.body.scrollTop > 200
					|| document.documentElement.scrollTop > 200) {

				scrollTopBtn.classList.add("show");

			} else {

				scrollTopBtn.classList.remove("show");
			}
		};

		/*
		 * ▲ボタンを押した場合、
		 * ページ上部へ戻る。
		 */
		function scrollToTop() {

			window.scrollTo({

				top : 0,

				behavior : "smooth"
			});
		}
	</script>


</body>

</html>