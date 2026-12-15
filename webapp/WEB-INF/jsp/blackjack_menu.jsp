<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ page import="model.User" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>ブラックジャック・メニュー</title>
<!-- 💡 分離したブラックジャック専用のCSSを読み込みます（キャッシュ対策で ?v=11 にします） -->
<link rel="stylesheet" href="css/blackjack.css?v=11">
<style>
/* ヘッダーエリア */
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

/* 左上：タイトル */
.app-title {
	font-size: 24px;
	font-weight: bold;
	letter-spacing: 3px;
	text-shadow: 0 2px 4px rgba(0,0,0,0.3);
        }

/* ユーザー情報 ＋ ハンバーガーをまとめるエリア */
.header-right {
    position: relative;        /* ドロップダウンメニューの基準位置 */
    display: flex;      
    align-items: center;
    justify-content: flex-end; /* 中身を完全に右端に寄せる */
    width: 420px;              /* ユーザー情報とボタンが綺麗に収まる横幅を確保 */
    height: 60px;              /* 高さを一定に固定 */
}

/* ユーザー情報（アイコン ＋ テキスト） */
.user-status {
    position: absolute;        /* 位置を固定 */
    top: 50%;                  /* 縦方向を中央揃えにするためのベース */
    right: 46px;
    white-space: nowrap;       /* 文字が途中で改行されるのを防ぐ */
    transform: translateY(-50%); /*縦方向をハンバーガーと完全に中央揃えにする */
    display: flex;
    align-items: center;
    gap: 8px;
    background: rgba(0, 0, 0, 0.2);
    padding: 6px 14px;
    border-radius: 20px;
    border: 1px solid rgba(255, 255, 255, 0.1);
}

/* 新規登録時に選んだ丸アイコン */
.user-avatar {
    width: 54px;
    height: 54px;
    border-radius: 50%;
    border: 2px solid white;
    box-shadow: 0 2px 4px rgba(0,0,0,0.2);
    object-fit: cover;
}

/* ログインテキスト */
.user-name {
    font-size: 15px;
    font-weight: bold;
    letter-spacing: 0.5px;
}

/* 右上：ハンバーガーアイコン */
.menu-trigger {
    background: none;
    border: none;
    cursor: pointer;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    width: 30px;
    height: 22px;
    padding: 0;
    position: absolute;       /* 親要素（header-right）の右端に固定 */
    right: 0;
    top: 50%;
    transform: translateY(-50%); /* 縦方向を中央揃えにする */
    z-index: 100;
}
.menu-trigger span {
    display: block;
    width: 100%;
    height: 3px;
    background-color: white;
    border-radius: 2px;
    transition: all 0.3s ease;
}

/* メニューオープン時のハンバーガーアニメーション */
.menu-trigger.active span:nth-child(1) {
    transform: translateY(9px) rotate(45deg);
}
.menu-trigger.active span:nth-child(2) {
    opacity: 0;
}
.menu-trigger.active span:nth-child(3) {
    transform: translateY(-10px) rotate(-45deg);
}
/* 直下に表示されるドロップダウンメニュー */
.dropdown-menu {
    position: absolute;
    top: 70px;/* 開く場所の上下指定 */
    right: 0;
    width: 180px;
    background-color: #141a18;
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 8px;
    box-shadow: 0 8px 24px rgba(0,0,0,0.4);
    list-style: none;
    padding: 6px 0;
    margin: 0;
    z-index: 90;
    display: none; 
}
.dropdown-menu.open {
            display: block !important; /* 他の要素の非表示設定を無視して強制表示する */
        }

/* ドロップダウンメニュー内のアイテム */
.dropdown-item {
            border-bottom: 1px solid rgba(255, 255, 255, 0.05);
        }
.dropdown-item:last-child {
            border-bottom: none;
        }
.dropdown-link {
            display: block;
            padding: 12px 20px;
            color: #eceff1;
            text-decoration: none;
            font-size: 15px;
            font-weight: bold;
            transition: background 0.2s;
            box-sizing: border-box;
            width: 100%;
        }
.dropdown-link:hover {
            background-color: #25332f;
        }

.dropdown-logout-btn {
            background: none;
            border: none;
            text-align: left;
            font-family: inherit;
            cursor: pointer;
            color: #ff6b6b;
        }
</style>
</head>
<body>
	<%
    // セッションから「ブラックジャックのルール表示済みフラグ」を取得
    Boolean bjRulesShown = (Boolean) session.getAttribute("blackjackRulesShown");
    boolean isFirstAccess = false;

    // まだフラグがない（＝初回アクセス）の場合
    if (bjRulesShown == null || !bjRulesShown) {
        isFirstAccess = true;
        // 次回からは表示しないようにフラグを「表示済み(true)」にする
        session.setAttribute("blackjackRulesShown", true);
    }
    %>
	<div class="header-container">
		<h1 class="logo-casino">TANAKAの遊び大全</h1>
		<!-- 右上：ユーザー情報 ＋ ハンバーガーメニュー -->
		<div class="header-right">      
			<%
			// 1. セッションからサーブレットが保存した「loginUser」を取り出す
			User loginUser = (User) session.getAttribute("loginUser");
			// 2. デフォルト値を用意（loginUserが空だった場合の安全対策）
			String userName = "TANAKA";
			String userIcon = "typhoon.png"; 
			// 3. loginUserが存在すれば、Userクラスのゲッターを使って名前とアイコンを取得
			if (loginUser != null) {
				userName = loginUser.getUserName(); 
				userIcon = loginUser.getIconId() + ".png"; // "icon01.png" になるよう調整
    		}
			%>
			<!--登録されたアイコンを動的に表示 -->
			<div class="user-status">
				<img src="images/<%= userIcon %>" alt="User Avatar" class="user-avatar">
				<!-- ログインユーザー名 -->
				<div class="user-name">
					<%= userName %> さんログイン中
				</div>
			</div>
			<!-- ハンバーガーアイコン -->
			<button class="menu-trigger" id="menuTrigger" onclick="toggleMenu()">
				<span></span>
				<span></span>
				<span></span>
			</button>
			<!--直下に展開するドロップダウンメニュー -->
			<ul class="dropdown-menu" id="dropdownMenu">
				<li class="dropdown-item">
					<a href="MainServlet?action=rule" class="dropdown-link" target="_blank">ルールブック</a>
				</li>
				<li class="dropdown-item">
					<form action="LogoutServlet" method="POST" style="margin: 0;">
						<button type="submit" class="dropdown-link dropdown-logout-btn">ログアウト</button>
					</form>
				</li>
			</ul>
		</div>
	</div>
	<!-- ブラックジャック：遊び方の簡単な説明（ポップアップモーダル） -->
	<div id="rulesModal" class="modal-overlay" onclick="closeRulesModal(event)">
		<div class="modal-content" onclick="event.stopPropagation()">
			<!-- 右上の✕（閉じる）ボタン -->
			<button type="button" class="modal-close-btn" onclick="closeRulesModal(event)">×</button>
			
			<!-- 💡ここが重要：外部CSSの「.modal-content .rules-section ul」と完璧に噛み合わせるためのクラス名です -->
			<div class="rules-section">
				<h3>ブラックジャック 遊び方・ルール</h3>
				<ul>
					<li>🃏 ゲームの目的</li>
					<li>ディーラー（親）よりも、カードの合計値を「21」に近づけること！</li>
					<li>🔢 カードの数え方</li>
					<li>・「2 〜 10」：そのまま数字通りに数えます。</li>
					<li>・「J / Q / K」：すべて「10」として数えます。</li>
					<li>・「A (エース)」：「1」または「11」の都合の良い方として数えられます。</li>
					<li>🕹️ 基本のルール</li>
					<li>1. 最初にプレイヤーとディーラーに2枚ずつカードが配られます。</li>
					<li>2. 合計値が「21」を超えない限り、何枚でもカードを追加（ヒット）できます。</li>
					<li>3. 追加を止める場合は「スタンド」を選択します。</li>
					<li>4. ディーラーは、合計値が「17」以上になるまで必ずカードを引き続けなければなりません。</li>
					<li>💥 勝敗とペナルティ（バースト）</li>
					<li>・カードの合計値が「21」を超えてしまうと、その時点で即負け（バースト）となります。</li>
					<li>・最初に配られた2枚が「A」と「10点札」の組み合わせだった場合、最強の役「ブラックジャック」となり、配当がアップします。</li>
				</ul>
			</div>

			<!-- 中央下部の「閉じる」ボタン -->
			<div style="text-align: center; margin-top: 25px;">
				<button type="button" onclick="closeRulesModal(event)" style="background: linear-gradient(135deg, #ffa500, #ff7f50); color: #1a1a1a; border: none; padding: 12px 40px; font-size: 16px; font-weight: bold; border-radius: 25px; cursor: pointer; box-shadow: 0 4px 10px rgba(0,0,0,0.3); transition: transform 0.2s;" onmouseover="this.style.transform='scale(1.05)'" onmouseout="this.style.transform='scale(1)'">
					閉じる
				</button>
			</div>
		</div>
	</div>

	<!-- 💡 ここが設定画面を包むメインの黒い大きな四角枠になります -->
	<div class="menu-container">
		<h1 class="logo-casino">BLACKJACK</h1>
		<h2>ゲームの設定</h2>
		
		<div class="start-section">
			<form action="BlackjackServlet" method="post">
				<input type="hidden" name="action" value="start">
				
				<div class="blackjack-form-content">
					<!-- 💡 対戦人数を囲む四角い枠 -->
					<div class="blackjack-setting-group">
						<h3>👥 対戦人数</h3>
						<select name="userCount" class="blackjack-select">
							<option value="1">1人プレイ</option>
							<option value="2">2人プレイ</option>
							<option value="3">3人プレイ</option>
							<option value="4">4人プレイ</option>
						</select>
					</div>
				
					<!-- 💡 対戦回数を囲む四角い枠 -->
					<div class="blackjack-setting-group">
						<h3>🃏 対戦回数</h3>
						<select name="maxRounds" class="blackjack-select">
							<option value="3">3回戦</option>
							<option value="5">5回戦</option>
							<option value="10">10回戦</option>
						</select>
					</div>
				</div>
			
				<button type="submit" class="btn-start">ゲーム開始</button>
			</form>
		</div>
		
		<div class="back-link">
    		<a href="MainServlet">トップへ戻る</a>
    	</div>
	</div>
	<script>
		/* ========================================
	 	* ブラックジャック：自動ポップアップ制御
	 	* ======================================== */
		window.onload = function() {
			// Java側で初回アクセスと判定された場合のみモーダルを開く
			var isFirst = <%= isFirstAccess %>;
			if (isFirst) {
				openRulesModal();
			}
		};

		function openRulesModal() {
			const modal = document.getElementById('rulesModal');
			modal.classList.add('show');
		}

		function closeRulesModal(event) {
			if (event) {
				event.stopPropagation();
			}
			const modal = document.getElementById('rulesModal');
			modal.classList.remove('show');
		}
		function toggleMenu() {
			// クリックイベントの伝播を防ぐ
			if (window.event) {
				window.event.stopPropagation();
			}
			const menu = document.getElementById('dropdownMenu');
			const trigger = document.getElementById('menuTrigger');
			menu.classList.toggle('open');
			trigger.classList.toggle('active');
		}
		// メニューの外側をクリックしたときにドロップダウンを閉じる
		document.addEventListener('click', function(event) {
			const menu = document.getElementById('dropdownMenu');
			const trigger = document.getElementById('menuTrigger');
        
			// クリックされた場所がメニュー自体やハンバーガーアイコンではない場合
			if (!menu.contains(event.target) && !trigger.contains(event.target)) {
				menu.classList.remove('open');
				trigger.classList.remove('active');
			}
		});
	</script>
</body>
</html>