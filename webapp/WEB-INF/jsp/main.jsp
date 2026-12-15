<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.User" %>

<!DOCTYPE html>
<html lang="ja">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TANAKAの遊び大全</title>

    <link href="https://googleapis.com" rel="stylesheet">

<style>
        /* ========================================
           全体レイアウト（高級カジノの深緑フェルトテーブル）
           ======================================== */
        body {
            margin: 0;
            padding: 0;
            background-color: #144534;
            background-image: 
                radial-gradient(circle at 50% 40%, #1f6b50 0%, #0d3023 85%),
                linear-gradient(rgba(0,0,0,0.15), rgba(0,0,0,0.45));
            font-family: 'Helvetica Neue', Arial, sans-serif;
            color: #ffffff;
            height: 100vh;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            overflow: hidden;
            position: relative;
        }

        /* ========================================
           ヘッダーエリア
           ======================================== */
        .header-container {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            padding: 24px;
            box-sizing: border-box;
            display: flex;
            justify-content: space-between;
            align-items: center;
            z-index: 10;
        }

        .logo-casino {
            font-family: 'Cinzel', serif;
            font-size: 2.3rem;
            font-weight: 700;
            letter-spacing: 3px;
            margin: 0;
            background: linear-gradient(135deg, #dfac6c 20%, #fce0ad 50%, #c5934a 80%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            filter: drop-shadow(0 2px 4px rgba(0, 0, 0, 0.4));
        }

        .header-right {
            position: relative;
            display: flex;
            align-items: center;
            justify-content: flex-end;
            width: 420px;
            height: 60px;
        }

        .user-status {
            position: absolute;
            top: 50%;
            right: 46px;
            white-space: nowrap;
            transform: translateY(-50%);
            display: flex;
            align-items: center;
            gap: 10px;
            background: rgba(0, 0, 0, 0.3);
            padding: 6px 16px;
            border-radius: 30px;
            border: 1px solid rgba(223, 172, 108, 0.3);
            backdrop-filter: blur(4px);
        }

        .user-avatar {
            width: 46px;
            height: 46px;
            border-radius: 50%;
            border: 2px solid #dfac6c;
            object-fit: cover;
        }

        .user-name {
            font-size: 14px;
            font-weight: 500;
            color: #fce0ad;
        }

        .menu-trigger {
            background: none;
            border: none;
            cursor: pointer;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            width: 26px;
            height: 18px;
            padding: 0;
            position: absolute;
            right: 0;
            top: 50%;
            transform: translateY(-50%);
            z-index: 100;
        }

        .menu-trigger span {
            display: block;
            width: 100%;
            height: 2px;
            background-color: #dfac6c;
            border-radius: 2px;
            transition: all 0.3s ease;
        }

        .menu-trigger.active span:nth-child(1) {
            transform: translateY(8px) rotate(45deg);
        }

        .menu-trigger.active span:nth-child(2) {
            opacity: 0;
        }

        .menu-trigger.active span:nth-child(3) {
            transform: translateY(-8px) rotate(-45deg);
        }

        .dropdown-menu {
            position: absolute;
            top: 70px;
            right: 0;
            width: 180px;
            background-color: rgba(13, 48, 35, 0.95);
            border: 1px solid rgba(223, 172, 108, 0.3);
            border-radius: 10px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.5);
            backdrop-filter: blur(8px);
            list-style: none;
            padding: 6px 0;
            margin: 0;
            z-index: 90;
            display: none;
        }

        .dropdown-menu.open {
            display: block !important;
        }

        .dropdown-item {
            border-bottom: 1px solid rgba(255, 255, 255, 0.05);
        }

        .dropdown-item:last-child {
            border-bottom: none;
        }

        .dropdown-link {
            display: block;
            padding: 12px 20px;
            color: #e0e0e0;
            text-decoration: none;
            font-size: 14px;
            font-weight: 500;
            transition: background 0.2s, color 0.2s;
            box-sizing: border-box;
            width: 100%;
        }

        .dropdown-link:hover {
            background-color: rgba(223, 172, 108, 0.15);
            color: #fce0ad;
        }

        .dropdown-link.dropdown-logout-btn {
            background: none;
            border: none;
            text-align: left;
            font-family: inherit;
            cursor: pointer;
            color: #ff8080;
        }

        /* ========================================
           中央：メニューエリア
           ======================================== */
        .menu-container {
            text-align: center;
            background: rgba(10, 35, 25, 0.35);
            padding: 65px 50px;
            border-radius: 24px;
            backdrop-filter: blur(8px);
            box-shadow: 0 30px 70px rgba(0, 0, 0, 0.6);
            border: 1px solid rgba(223, 172, 108, 0.25);
            width: 90%;
            max-width: 1150px;
        }

        .menu-subtitle {
            font-family: 'Cinzel', 'Hiragino Mincho ProN', serif;
            font-size: 22px;
            font-weight: 600;
            letter-spacing: 4px;
            margin-bottom: 45px;
            display: inline-flex;
            flex-direction: column;
            align-items: center;
            gap: 14px;
            background: linear-gradient(135deg, #dfac6c 20%, #fce0ad 50%, #c5934a 80%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            filter: drop-shadow(0 2px 3px rgba(0, 0, 0, 0.5));
        }

        .menu-subtitle::before,
        .menu-subtitle::after {
            content: "";
            display: block;
            width: 120px;
            height: 1px;
            background: linear-gradient(90deg, transparent, rgba(223, 172, 108, 0.8), transparent);
        }

        .game-grid {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 16px;
            padding: 25px 0;
        }

        /* ========================================
           🃏 トランプ風カードボタン
           ======================================== */
        .game-btn {
            background: linear-gradient(135deg, #fffffb 0%, #f3ece0 100%);
            color: #1a1a1a;
            border: 2.5px solid #b38728;
            outline: 1.5px solid rgba(179, 135, 40, 0.5);
            outline-offset: -7px;
            border-radius: 12px;
            width: 165px;
            height: 235px;
            padding: 16px;
            cursor: pointer;
            box-shadow: -8px 14px 35px rgba(0, 0, 0, 0.55), inset 0 0 15px rgba(179, 135, 40, 0.1);
            transition: all 0.35s cubic-bezier(0.18, 0.89, 0.32, 1.28);
            position: relative;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            align-items: center;
            user-select: none;
            transform-origin: bottom center;
            overflow: hidden;
        }

        .game-btn:nth-child(1) { transform: rotate(-13deg) translateY(16px); z-index: 1; }
        .game-btn:nth-child(2) { transform: rotate(-6deg) translateY(5px);  z-index: 2; }
        .game-btn:nth-child(3) { transform: rotate(0deg) translateY(-2px);  z-index: 3; }
        .game-btn:nth-child(4) { transform: rotate(6deg) translateY(5px);   z-index: 2; }
        .game-btn:nth-child(5) { transform: rotate(13deg) translateY(16px); z-index: 1; }

        .game-btn::before {
            content: attr(data-card-rank) "\A" attr(data-card-suit);
            white-space: pre-wrap;
            position: absolute;
            top: 10px;
            left: 12px;
            font-family: 'Cinzel', serif;
            font-size: 15px;
            font-weight: 700;
            line-height: 1.15;
            color: #990000;
            text-align: center;
            z-index: 4;
        }

        .game-btn::after {
            content: attr(data-card-rank) "\A" attr(data-card-suit);
            white-space: pre-wrap;
            position: absolute;
            bottom: 10px;
            right: 12px;
            font-family: 'Cinzel', serif;
            font-size: 15px;
            font-weight: 700;
            line-height: 1.15;
            color: #990000;
            transform: rotate(180deg);
            text-align: center;
            z-index: 4;
        }

        .game-btn-content {
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            height: 100%;
            text-align: center;
            z-index: 3;
            position: relative;
        }

        .game-title-text {
            writing-mode: vertical-rl;
            text-orientation: upright;
            font-family: 'Cinzel', 'Hiragino Mincho ProN', 'Yu Mincho', serif;
            font-size: 24px;
            font-weight: 800;
            color: #1a1a1a;
            letter-spacing: 4px;
            text-shadow: 0 1px 2px rgba(255,255,255,0.9);
            transition: transform 0.35s ease, color 0.35s ease;
            height: 75%;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        /* ========================================
           ✨ 巨大スートが「下から上に」舞い上がるアニメーション
           ======================================== */
        .card-suits-animation {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
            z-index: 1;
            opacity: 0;
            transition: opacity 0.3s ease;
        }

        .floating-suit {
            position: absolute;
            font-size: 56px; 
            opacity: 0.22;
            animation: riseUp 1.5s linear infinite;
        }

        .floating-suit:nth-child(1) { left: 15%; color: #990000; animation-delay: 0s; }
        .floating-suit:nth-child(2) { left: 50%; color: #b38728; animation-delay: 0.5s; }
        .floating-suit:nth-child(3) { left: 75%; color: #990000; animation-delay: 1.0s; }

        @keyframes riseUp {
            0% {
                transform: translateY(220px) rotate(0deg);
                opacity: 0;
            }
            25% {
                opacity: 0.25;
            }
            75% {
                opacity: 0.25;
            }
            100% {
                transform: translateY(-40px) rotate(180deg);
                opacity: 0;
            }
        }

        /* ========================================
           🎲 ライアーズダイス専用：サイコロが「下から上に」舞い上がるアニメーション
           ======================================== */
        .dice-rain-animation {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
            z-index: 1;
            opacity: 0;
            transition: opacity 0.3s ease;
        }

        .falling-dice {
            position: absolute;
            font-size: 48px;
            opacity: 0.3;
            animation: diceRise 1.6s linear infinite;
        }

        .falling-dice:nth-child(1) { left: 15%; color: #1a4d2e; animation-delay: 0s; }
        .falling-dice:nth-child(2) { left: 52%; color: #b38728; animation-delay: 0.5s; }
        .falling-dice:nth-child(3) { left: 78%; color: #990000; animation-delay: 1.0s; }

        @keyframes diceRise {
            0% {
                transform: translateY(220px) rotate(0deg);
                opacity: 0;
            }
            25% {
                opacity: 0.35;
            }
            75% {
                opacity: 0.35;
            }
            100% {
                transform: translateY(-40px) rotate(240deg);
                opacity: 0;
            }
        }

        /* ========================================
           🌟 びかー――っ！！ホバー演出
           ======================================== */
        .game-btn:hover {
            transform: translateY(-50px) scale(1.18) rotate(0deg) !important;
            border-color: #fff1c1;
            outline-color: rgba(255, 241, 193, 0.95);
            background: linear-gradient(135deg, #ffffff 0%, #fffaeb 100%);
            
            box-shadow: 
                0 40px 80px rgba(0, 0, 0, 0.85), 
                0 0 35px rgba(255, 215, 0, 0.9), 
                0 0 70px rgba(255, 215, 0, 0.6),
                0 0 110px rgba(180, 0, 0, 0.4);
            
            z-index: 50 !important;
        }

        .game-btn:hover .card-suits-animation,
        .game-btn:hover .dice-rain-animation {
            opacity: 1;
        }

        .game-btn:hover .game-title-text {
            transform: scale(1.08);
            color: #800000;
            text-shadow: 0 1px 2px rgba(255,255,255,0.8);
        }

        .game-btn:active {
            transform: translateY(-40px) scale(1.12) rotate(0deg) !important;
        }
    </style>
</head>

<body>
    <div class="header-container">
        <h1 class="logo-casino">TANAKAの遊び大全</h1>
        <div class="header-right">
            <%
            User loginUser = (User) session.getAttribute("loginUser");
            String userName = "TANAKA";
            String userIcon = "typhoon";
            if (loginUser != null) {
                userName = loginUser.getUserName();
                userIcon = loginUser.getIconId() + ".png";
            }
            %>
            <div class="user-status">
                <img src="<%= request.getContextPath() %>/images/<%= userIcon %>" alt="User Avatar" class="user-avatar">
                <div class="user-name"><%= userName %> さんログイン中</div>
            </div>
            <button class="menu-trigger" id="menuTrigger" onclick="toggleMenu(event)" type="button">
                <span></span> <span></span> <span></span>
            </button>
            <ul class="dropdown-menu" id="dropdownMenu">
                <li class="dropdown-item">
                    <a href="MainServlet?action=rule" class="dropdown-link" target="_blank">ルールブック</a>
                </li>
                <li class="dropdown-item">
                    <form action="${pageContext.request.contextPath}/LogoutServlet" method="POST" style="margin: 0;">
                        <button type="submit" class="dropdown-link dropdown-logout-btn">ログアウト</button>
                    </form>
                </li>
            </ul>
        </div>
    </div>

    <div class="menu-container">
        <div class="menu-subtitle">プレイするゲームを選択してください</div>
        
        <div class="game-grid">
            <!-- 大富豪 (K ♠) -->
            <button type="button" onclick="location.href='${pageContext.request.contextPath}/DaifugoServlet'" class="game-btn" data-card-rank="K" data-card-suit="♠">
                <div class="card-suits-animation">
                    <span class="floating-suit">♠</span>
                    <span class="floating-suit">♦</span>
                    <span class="floating-suit">♣</span>
                </div>
                <div class="game-btn-content">
                    <span class="game-title-text">大富豪</span>
                </div>
            </button>
            
            <!-- UNO (Q ♥) -->
            <button type="button" onclick="location.href='${pageContext.request.contextPath}/UnoServlet'" class="game-btn" data-card-rank="Q" data-card-suit="♥">
                <div class="card-suits-animation">
                    <span class="floating-suit">♥</span>
                    <span class="floating-suit">♠</span>
                    <span class="floating-suit">♦</span>
                </div>
                <div class="game-btn-content">
                    <span class="game-title-text">UNO</span>
                </div>
            </button>
            
            <!-- ソリティア (J ♦) -->
            <button type="button" onclick="location.href='${pageContext.request.contextPath}/SolitaireServlet'" class="game-btn" data-card-rank="J" data-card-suit="♦">
                <div class="card-suits-animation">
                    <span class="floating-suit">♦</span>
                    <span class="floating-suit">♣</span>
                    <span class="floating-suit">♥</span>
                </div>
                <div class="game-btn-content">
                    <span class="game-title-text">ソリティア</span>
                </div>
            </button>
            
            <!-- ライアーズダイス (10 ♣) -->
            <button type="button" onclick="location.href='${pageContext.request.contextPath}/MainServlet?action=liarsDiceRule'" class="game-btn" data-card-rank="10" data-card-suit="♣">
                <div class="dice-rain-animation">
                    <span class="falling-dice">⚀</span>
                    <span class="falling-dice">⚃</span>
                    <span class="falling-dice">⚅</span>
                </div>
                <div class="game-btn-content">
                    <span class="game-title-text" style="font-size: 24px; letter-spacing: 3px;">ライアーズダイス</span>
                </div>
            </button>
            
            <!-- ブラックジャック (A ♠) -->
            <button type="button" onclick="location.href='${pageContext.request.contextPath}/BlackjackServlet?menu=true'" class="game-btn" data-card-rank="A" data-card-suit="♠">
                <div class="card-suits-animation">
                    <span class="floating-suit">♠</span>
                    <span class="floating-suit">♦</span>
                    <span class="floating-suit">♣</span>
                </div>
                <div class="game-btn-content">
                    <span class="game-title-text" style="font-size: 24px; letter-spacing: 3px;">ブラック<br>ジャック</span>
                </div>
            </button>
        </div>
    </div>

    <script>
        function toggleMenu(event) {
            if (event) event.stopPropagation();
            const menu = document.getElementById('dropdownMenu');
            const trigger = document.getElementById('menuTrigger');
            menu.classList.toggle('open');
            trigger.classList.toggle('active');
        }

        document.addEventListener('click', function(event) {
            const menu = document.getElementById('dropdownMenu');
            const trigger = document.getElementById('menuTrigger');
            if (!menu.contains(event.target) && !trigger.contains(event.target)) {
                menu.classList.remove('open');
                trigger.classList.remove('active');
            }
        });
    </script>
</body>
</html>