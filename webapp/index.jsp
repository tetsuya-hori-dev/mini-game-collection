<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>ログイン - TANAKAの遊び大全</title>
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
/* 背景のサイコロの共通設定 */
.bg-dice {
            position: absolute;
            font-size: 50px; /* サイコロの大きさ */
            opacity: 0.3; /* 背景に馴染むよう少しだけ薄くする */
            z-index: 1;
            animation: fallAndRotate 12s infinite linear;
            top: -60px;
        }

/*サイコロごとに降る位置とタイミングをずらす */
.dice1 { left: 10%; animation-delay: 0s; }
.dice2 { left: 30%; animation-delay: 3s; animation-duration: 15s; }
.dice3 { left: 75%; animation-delay: 1s; animation-duration: 10s; }
.dice4 { left: 90%; animation-delay: 5s; }

/*上から下へ回転しながら落ちるアニメーション */
@keyframes fallAndRotate {
            0% { transform: translateY(0) rotate(0deg); opacity: 0; }
            10% { opacity: 1; }
            90% { opacity: 1; }
            100% { transform: translateY(110vh) rotate(360deg); opacity: 0; }
        }

/* 3Dアニメーションのコンテナ*/
.animation-container {
            width: 200px;
            height: 200px;
            perspective: 1000px;
            margin-bottom: 30px; 
            z-index: 10;
        }

.cube {
            width: 100%;
            height: 100%;
            position: relative;
            transform-style: preserve-3d;
            animation: cubeRotate 10s infinite linear;
        }

.cube-face {
            position: absolute;
            width: 200px;
            height: 200px;
            display: flex;
            justify-content: center;
            align-items: center;
            color: #ffffff;
            font-weight: bold;
            font-size: 24px; 
            text-transform: uppercase;
            text-shadow: 0 0 5px #fff, 0 0 10px #ff3c3c, 0 0 20px #ff3c3c;
            backface-visibility: visible;
            text-align: center;
            word-break: break-word;
            padding: 10px;
            box-sizing: border-box;
            background: rgba(30, 9, 58, 0.4);
            border: 3px solid;
            border-image: linear-gradient(135deg, #ff007f, #7928ca) 1;
            box-shadow: 0 0 25px rgba(255, 0, 127, 0.5), inset 0 0 15px rgba(121, 40, 202, 0.5);
        }

.front  { transform: rotateY(0deg) translateZ(100px); }
.back   { transform: rotateY(180deg) translateZ(100px); }
.right  { transform: rotateY(90deg) translateZ(100px); }
.left   { transform: rotateY(-90deg) translateZ(100px); }
.top    { transform: rotateX(90deg) translateZ(100px); }
.bottom { transform: rotateX(-90deg) translateZ(100px); }

@keyframes cubeRotate {
            0% { transform: rotateX(0deg) rotateY(0deg); }
            100% { transform: rotateX(360deg) rotateY(360deg); }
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
            background: linear-gradient(45deg, #B38728 23%, #FBF5B7 38%, #DAA520 56%, #AA771C 86%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            
            /* 文字の輪郭をくっきりさせる薄い影 */
            filter: drop-shadow(2px 2px 3px rgba(0,0,0,0.5));
        }

/* 中央のログインボックス（50menu-containerと統一） */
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
            text-shadow: 0 2px 4px rgba(0,0,0,0.3);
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

</style>
</head>
<body>
<!--背景で降らせるサイコロ -->
    <div class="bg-dice dice1">🎲</div>
    <div class="bg-dice dice2">🎲</div>
    <div class="bg-dice dice3">🎲</div>
    <div class="bg-dice dice4">🎲</div>

    <!-- 金色グラデーションのタイトルロゴ -->
    <h1 class="logo-casino">TANAKAの遊び大全</h1>

    <!-- 中央：ログインボックス -->
    <div class="login-container">
        <div class="login-subtitle">ログイン</div>
        
        <!-- ログイン認証処理を行うサーブレットへPOST送信 -->
        <form action="${pageContext.request.contextPath}/LoginServlet" method="POST">
            <!-- ユーザー名入力 -->
            <div class="input-group">
                <label for="use_rname">ユーザー名</label>
                <input type="text" id="user_name" name="user_name" class="form-control" required placeholder="ユーザー名を入力してください" autocomplete="user_name">
            </div>
            
            <!-- パスワード入力 -->
            <div class="input-group">
                <label for="password">パスワード</label>
                <input type="password" id="password" name="password" class="form-control" required placeholder="パスワードを入力してください" autocomplete="current-password">
            </div>
            <%-- ログイン失敗時のエラーメッセージを表示する場所 --%>
  			<%  String errorMessage = (String) request.getAttribute("errorMessage");
     			 if (errorMessage != null) {
        	%>
    		<p style="color: red; text-align: center; font-weight: bold;"><%= errorMessage %></p>
			<%
   			 }
			%>
            <!-- ログインボタン -->
            <button type="submit" class="login-btn">ログイン</button>
            
            <!-- ボックスの下方に配置した新規登録への導線 -->
            <div class="signup-redirect">
                <a href="${pageContext.request.contextPath}/RegisterServlet" class="signup-link">新規登録はこちら</a>
            </div>
        </form>
    </div>

</body>
</html>