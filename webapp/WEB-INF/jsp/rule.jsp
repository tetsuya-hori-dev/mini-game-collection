<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // パラメータを受け取って「大富豪/UNOモード」かどうかを判定する
    String target = request.getParameter("target");
    boolean isDaifugoOnly = "daifugo".equals(target);
    boolean isUnoOnly = "uno".equals(target);
%>
<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="UTF-8">
<title>ルールブック - TANAKAの遊び大全</title>
<style>
body {
            background-color: #1a1a1a;
            color: #ffffff;
            font-family: 'Helvetica Neue', Arial, sans-serif;
            margin: 0;
            padding: 0;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center; 
            box-sizing: border-box;
            
            background-image: 
                linear-gradient(to top, rgba(26, 26, 26, 0) 90%, #1a1a1a 100%),
                linear-gradient(to right, #1a1a1a 0%, rgba(26, 26, 26, 0) 15%, rgba(26, 26, 26, 0) 85%, #1a1a1a 100%), 
                linear-gradient(rgba(26, 26, 26, 0.05), rgba(26, 26, 26, 0.3)),
                url('images/casinoCard.png');
            background-repeat: no-repeat;
            background-position: center bottom;
            background-attachment: fixed;
    		background-size: cover; 
    
    		padding: 40px 20px; /* スクロール時の上下の余白を少し広めに確保 */
    		scroll-behavior: smooth;
        }

/* 中央：ルールブックコンテナ */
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

.rule-title {
            font-size: 2.15rem;
            color: #fce0ad;
            text-align: center;
            margin-bottom: 30px;
            border-bottom: 2px solid #dfac6c;
            padding-bottom: 10px;
        }

/* 横並び：ボタンの親要素を完全にGrid化 */
.game-menu-grid {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 12px;
            margin-bottom: 20px;
        }

/* ボタン単体のスタイル */
.rule-tab-btn {
            font-size: 1.45rem;
            font-weight: 500;
            color: #dfac6c;
            padding: 18px 4px;
            text-align: center;
            background: rgba(223, 172, 108, 0.05);
            border: 1px solid rgba(223, 172, 108, 0.4);
            border-radius: 6px;
            cursor: pointer;
            user-select: none;
            transition: all 0.3s ease;
            white-space: nowrap;
            display: flex;
            align-items: center;
            justify-content: center;
        }

.rule-tab-btn:hover {
            background: rgba(223, 172, 108, 0.15);
            color: #fce0ad;
            border-color: #dfac6c;
        }

/* 選択されているボタンの輝きエフェクト */
.rule-tab-btn.active {
            background: linear-gradient(135deg, #dfac6c, #755715);
            color: #fff;
            border-color: #dfac6c;
            box-shadow: 0 0 10px rgba(223, 172, 108, 0.4);
        }

/* 説明文ボックス */
.rule-content-box {
            display: none;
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

/* アクティブな説明文だけを表示 */
.rule-content-box.active {
            display: block;
        }

@keyframes fadeIn {
            from { opacity: 0; transform: translateY(5px); }
            to { opacity: 1; transform: translateY(0); }
        }

/* ルールセクション内の見出し */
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

/* 戻るボタン */
.back-btn-container {
            text-align: center;
            margin-top: 25px;
            border-top: 1px solid rgba(223, 172, 108, 0.2);
            padding-top: 20px;
        }

.back-btn {
    display: inline-block;              /* 100%幅を適用するためにblockに変更 */
    width: auto;
	min-width: 200px;
    background: linear-gradient(135deg, #ffa500, #ff7f50); /*オレンジ〜コーラル */
    color: #1a1a1a !important;   /* 高級感のあるダークグレーの文字色 */
    border: none;
    padding: 16px;
    font-size: 18px;
    font-weight: bold;
    border-radius: 12px;
    cursor: pointer;
    text-decoration: none;       /* リンクの下線を消す設定 */
    box-shadow: 0 6px 12px rgba(0, 0, 0, 0.25);
    transition: transform 0.2s, box-shadow 0.2s, background 0.2s;
    margin-top: 15px;
    margin-bottom: 30px;
    letter-spacing: 2px;
    box-sizing: border-box;      /* パディングによる幅のハミ出しを防止 */
    text-align: center;          /* 文字を中央寄せ */
}

/* ホバー時の動き（浮き上がりと輝きの追加） */
.back-btn:hover {
    color: #1a1a1a !important;   /* ホバー時も文字色を維持 */
    transform: translateY(-2px);
    box-shadow: 0 8px 16px rgba(255, 127, 80, 0.4); /* コーラル系の光る影に変更 */
}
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
    opacity: 0;            /* 初期状態は透明 */
    pointer-events: none;  /* 初期状態はクリック無効 */
    transition: opacity 0.3s, transform 0.2s, box-shadow 0.2s;
    user-select: none;
}

/* ホバー時に少し浮き上がるエフェクト */
.scroll-top-btn:hover {
    transform: translateY(-3px);
    box-shadow: 0 6px 15px rgba(255, 127, 80, 0.5);
}

/* 💡 JavaScriptでこのクラスがつくと画面に出現する */
.scroll-top-btn.show {
    opacity: 1;
    pointer-events: auto;
}

<% if (isDaifugoOnly) { %>
    .game-menu-grid,
    #uno,
    #solitaire,
    #liarsdice,
    .back-btn-container {
        display: none !important;
    }
    /* bodyは透明にせず、ルールブックを囲う箱だけを透過・枠線なしにする */
    .rule-container {
        background: transparent !important;
        border: none !important;
        box-shadow: none !important;
        padding: 0 !important;
        margin: 0 !important;
        max-width: 100% !important;
    }
<% } %>
    
<% if (isUnoOnly) { %> 
    .game-menu-grid,
    #solitaire,
    #daifugo,
    #liarsdice,
    #blackjack,
    .back-btn-container {
        display: none !important;
    }
    
    #uno {
            display: block !important;
        }
    
    #uno h3 {
            text-align: center !important;
            justify-content: center !important;
            display: flex !important;
        }
        
     /* ルールコンテナやゲーム外枠の調整が必要な場合 */
    .rule-container {
            background: transparent !important;
            border: none !important;
            box-shadow: none !important;
            padding: 0 !important;
            margin: auto !important;
            max-width: 800px !important;
            width: 100% !important;
            position: relative !important;
            top: auto !important;
            left: auto !important;
        }
    
    #firstTimeRuleModal,
.rule-modal-overlay {
    /* 画像を背景に設定 */
    background-image: url('images/casinoCard.png') !important;
    background-size: cover !important; /* 画面全体に綺麗に広げる */
    background-position: center !important;
    background-repeat: no-repeat !important;
    
    /* もし画像だけだと文字が見づらい場合、うっすら暗いフィルターを重ねたいときはこう書けます */
    /* background: linear-gradient(rgba(0, 0, 0, 0.8), rgba(0, 0, 0, 0.8)), url('images/casinoCard.png') !important; */

    /* 配置と重なり順の固定 */
    display: flex !important;
    align-items: center !important;
    justify-content: center !important;
    position: fixed !important;
    top: 0 !important;
    left: 0 !important;
    width: 100vw !important;
    height: 100vh !important;
    z-index: 999999 !important;
}

/* ルールが書いてある中のボックスは、すっきりした暗めの背景にしてメリハリをつける */
.rule-modal-box {
    background: rgba(15, 15, 20, 0.92) !important;
    border: 2px solid #dfac6c !important;
    box-shadow: 0 0 30px rgba(0, 0, 0, 0.8) !important;
    border-radius: 16px !important;
    padding: 30px !important;
    max-width: 900px !important;
    width: 92% !important;
    height: 85vh !important;
    display: flex !important;
    flex-direction: column !important;
    box-sizing: border-box !important;
}
    
<% } %>

</style>
</head>
<body>

    <!-- 中央：ルールブックボックス -->
    <div class="rule-container">
        <div class="rule-title">ルールブック</div>
        
        <!-- 4つ横並び -->
        <div class="game-menu-grid">
            <div class="rule-tab-btn active" onclick="switchGame('daifugo', this)">大富豪</div>
            <div class="rule-tab-btn" onclick="switchGame('uno', this)">UNO</div>
            <div class="rule-tab-btn" onclick="switchGame('solitaire', this)">ソリティア</div>
            <div class="rule-tab-btn" onclick="switchGame('blackjack', this)">ブラックジャック</div>
            <div class="rule-tab-btn" onclick="switchGame('liarsdice', this)">ライアーズダイス</div>
        </div>

        <!-- 各ゲームのルール説明コンテンツ -->
        <!-- 最初はactiveクラスで大富豪を表示） -->
        <!-- 大富豪 -->
        <div id="daifugo" class="rule-content-box active">
            <div class="rule-section">
                <h3>👑 大富豪のルール 👑</h3>
                
                <h4 style="color: #fce0ad; margin: 15px 0 8px 0; font-size: 1.4rem;">🎯 ゲームの目的</h4>
                <p style="margin-bottom: 25px; font-size: 1.25rem;">手札を一番早くすべて使い切ること！</p>

                <h4 style="color: #fce0ad; margin: 15px 0 8px 0; font-size: 1.4rem;">🕹️ 基本のルール</h4>
                <div style="padding-left: 0.5rem; line-height: 1.7; font-size: 1.25rem;">
                    <p style="margin: 0 0 10px 0;">1. カードには強さがあります。<br>
                       <span style="color: #dfac6c; font-weight: bold; padding-left: 1.2rem; display: inline-block; margin-top: 4px; font-size: 1.25rem;">
                           3 ＜ 4 ＜ 5 ＜ 6 ＜ 7 ＜ 8 ＜ 9 ＜ 10 ＜ J ＜ Q ＜ K ＜ A ＜ 2
                       </span>
                    </p>
                    <p style="margin: 0 0 10px 0;">2. 最初の人が「1枚出し」「複数枚出し」など、自分の好きな出し方でスタートします。<br>
                       <span style="font-size: 1.2rem; color: #a0a0a0; padding-left: 1.2rem; display: block; margin-top: 2px;">
                           ※「複数枚出し」：同じ数字のカードを同時に出すこと。
                       </span>
                    </p>
                    <p style="margin: 0 0 10px 0;">3. 次の人は、直前の人が出した枚数と出し方に合わせてカードを出します。出せるカードがない場合は「パスボタン」を押します。</p>
                    <p style="margin: 0 0 10px 0;">4. 手札のカードを全部出し切った順に階級が決まります。</p>
                    <p style="margin: 0 0 10px 0;">5. 全員がパスしたら、その場に出ているカードがすべて消え、最後に強いカードを出した人からカードを出します。</p>
                    <p style="margin: 0 0 25px 0;">6. 手札がなくなるまで続けます。</p>
                </div>

                <h4 style="color: #fce0ad; margin: 15px 0 8px 0; font-size: 1.4rem;">⚡ 特殊ルール</h4>
                <div style="padding-left: 0.5rem; line-height: 1.7; font-size: 1.25rem;">
                    <p style="margin: 0 0 14px 0;">
                        <strong style="color: #dfac6c; font-size: 1.25rem;">・[ジョーカー]</strong><br>
                        どんなカードの代わりにもなります。<br>
                        1枚出しの場合には、前の人が出したカードより強いカードとして使えます。<br>
                        複数枚出しの場合には、手札が足りないときに、足りない数字の代わりとして組み込むことができます。
                    </p>
                    <p style="margin: 0 0 14px 0;">
                        <strong style="color: #dfac6c; font-size: 1.25rem;">・[8切り（やぎり、はちぎり）]</strong><br>
                        8を1枚あるいは複数枚（ジョーカー含む）出したときは、強制的にそのターンが終了し、次に自分からカードを出すことができます。
                    </p>
                    <p style="margin: 0 0 14px 0;">
                        <strong style="color: #dfac6c; font-size: 1.25rem;">・[スートしばり]</strong><br>
                        直前に出されたカードと同じスート（マーク）のカードを出せたとき、同ターン終了まで同じスートのカードしか出せなくなります。<br>
                        ジョーカーを含む手ではしばりは発生しませんが、発生後にジョーカーを含んだ手を出してもしばりは継続します。
                    </p>
                    <p style="margin: 0 0 14px 0;">
                        <strong style="color: #dfac6c; font-size: 1.25rem;">・[スペ3返し]</strong><br>
                        ジョーカー1枚出しに対してのみ、♠3で場を流すことができます。<br>
                        この瞬間のみ♠3がジョーカーに勝ちます。<br>
                        場は流れ、♠3を出した人から再スタートします。<br>
                        <span style="font-size: 1.2rem; color: #a0a0a0; padding-left: 1rem; display: block; margin-top: 4px;">
                            ※スートしばりが発生している場合にも♠3は出すことができます。<br>
                        </span>
                    </p>
                    <p style="margin: 0 0 14px 0;">
                        <strong style="color: #dfac6c; font-size: 1.25rem;">・[革命]</strong><br>
                        同じ数字のカードを4枚同時に出すと革命が発生します。ジョーカーを他のカードの代わりとして使用して4枚の組み合わせを作った場合も革命となります。<br>
                        革命が発生すると、ゲーム終了時までジョーカーを除くカードの強さが逆転します。<br>
                        3が最も強く、2が最も弱くなります。
                    </p>
                    <p style="margin: 0 0 25px 0;">
                        <strong style="color: #dfac6c; font-size: 1.25rem;">・[革命返し]</strong><br>
                        革命中に再び革命を成立させると「革命返し」となります。<br>
                        革命返しが発生すると革命状態が解除され、通常のカードの強さに戻ります。
                    </p>
                </div>

                <h4 style="color: #fce0ad; margin: 15px 0 8px 0; font-size: 1.4rem;">★ 順位のつけ方</h4>
                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px; line-height: 1.7; font-size: 1.25rem; width: 100%; max-width: 850px; margin: 0 auto 15px auto; box-sizing: border-box;">
    
    			<!-- 4人用のボックス -->
    			<div style="background: rgba(255, 255, 255, 0.02); border: 1px solid rgba(223, 172, 108, 0.2); border-radius: 6px; padding: 15px; width: 100%; box-sizing: border-box;">
        			<span style="color: #dfac6c; font-weight: bold; display: block; margin-bottom: 6px; font-size: 1.25rem; text-align: center;">参加者が4人の場合</span>
        			👑 1位：大富豪<br>
        			💎 2位：富豪<br>
        			🪙 3位：貧民<br>
        			💸 4位：大貧民
    			</div>
    			
    			<!-- 5人用のボックス -->
    			<div style="background: rgba(255, 255, 255, 0.02); border: 1px solid rgba(223, 172, 108, 0.2); border-radius: 6px; padding: 15px; width: 100%; box-sizing: border-box;">
        			<span style="color: #dfac6c; font-weight: bold; display: block; margin-bottom: 6px; font-size: 1.25rem; text-align: center;">参加者が5人の場合</span>
        			👑 1位：大富豪<br>
                        💎 2位：富豪<br>
                        💰 3位：平民<br>
                        🪙 4位：貧民<br>
                        💸 5位：大貧民<br>
	    			</div>


                </div>
            </div>
        </div>
        <!-- UNO -->
		<div id="uno" class="rule-content-box">
            <div class="rule-section">
                <h3>🔵 🟢 🟡 🔴 UNOのルール 🔴 🟡 🟢 🔵</h3>
                
                <h4 style="color: #fce0ad; margin: 20px 0 8px 0; font-size: 1.4rem;">🎯 ゲームの目的</h4>
                <p style="margin-bottom: 25px; font-size: 1.25rem;">手札のカードを最初にすべて無くした人が勝ち！</p>

                <h4 style="color: #fce0ad; margin: 20px 0 8px 0; font-size: 1.4rem;">🕹️ 基本のルール</h4>
                <div style="padding-left: 0.5rem; line-height: 1.7; font-size: 1.25rem;">
                    <p style="margin: 0 0 10px 0;">1. 各プレイヤーに7枚ずつカードを配ります。</p>
                    <p style="margin: 0 0 10px 0;">2. 最初のカードは山札の一番上をめくって場のカードにします。</p>
                    <p style="margin: 0 0 10px 0;">3. 場に出ているカードと「同じ色」「同じ数字」「同じ記号」のいずれかに該当するカードを1枚出します。</p>
                    <p style="margin: 0 0 10px 0;">4. 1ターンに出せるカードは1枚のみとし、同じ数字のカードを複数枚まとめて出すことはできません。</p>
                    <p style="margin: 0 0 10px 0;">5. 出せるカードがない場合は、山札から1枚カードを引きます。</p>
                    <p style="margin: 0 0 10px 0;">6. 手札が残り1枚になった場合、「UNO」ボタンを押します。</p>
                    <p style="margin: 0 0 10px 0;">7. UNOボタンを押し忘れたまま次のプレイヤーがカードを出した場合、ペナルティとして山札から2枚カードが配られます。</p>
                    <p style="margin: 0 0 10px 0;">8. 特殊カードを最後の1枚として出した場合でも、そのカードの効果を適用したうえで上がりとなります。</p>
                    <p style="margin: 0 0 25px 0;">9. 手札が0枚になったプレイヤーを勝者とし、ゲームを終了します。</p>
                </div>

                <h4 style="color: #fce0ad; margin: 20px 0 8px 0; font-size: 1.4rem;">⚡ 特殊カードの効果</h4>
                <div style="padding-left: 0.5rem; line-height: 1.7; font-size: 1.25rem;">
                    <p style="margin: 0 0 12px 0;"><strong style="color: #dfac6c; font-size: 1.25rem;">・[ ➕2（ドロー2） ]：</strong> 次の人はカードを2枚引いて、自分の番がスキップされます。</p>
                    <p style="margin: 0 0 12px 0;"><strong style="color: #dfac6c; font-size: 1.25rem;">・[ 🔄 (リバース) ]：</strong> 順番の方向が逆になります。</p>
                    <p style="margin: 0 0 12px 0;"><strong style="color: #dfac6c; font-size: 1.25rem;">・[ 🚫 (スキップ) ]：</strong> 次の人の番を1回飛ばします。</p>
                    <p style="margin: 0 0 12px 0;"><strong style="color: #dfac6c; font-size: 1.25rem;">・[ 🌈 (ワイルド) ]：</strong> 好きな色を指定して出すことができます。</p>
                    <p style="margin: 0 0 12px 0;"><strong style="color: #dfac6c; font-size: 1.25rem;">・[ 🔀 (シャッフルワイルド) ]：</strong><br>
                        全員のカードを集めてシャッフルし、自分の左隣の人から1枚ずつ順番にカードが配られます。カードが増える人も減る人もいます。<br>
                        好きな色を宣言し、次の人に順番が移ります。<br>
                        場のカードが何であっても自由に出すことができます。
                    </p>
                    <p style="margin: 0 0 25px 0;"><strong style="color: #dfac6c; font-size: 1.25rem;">・[ ➕4 (ワイルドドロー4) ]：</strong> 好きな色を指定して出すことができます。次の人はカードを4枚引いて、自分の番がスキップされます。</p>
                </div>

                <h4 style="color: #fce0ad; margin: 20px 0 8px 0; font-size: 1.4rem;">🃏 山札がなくなった場合</h4>
                <p style="line-height: 1.7; margin-bottom: 10px; font-size: 1.25rem;">山札がなくなった場合は、場に出ている一番上のカードを残し、それ以外の捨て札をシャッフルして新しい山札にします。</p>
            </div>
        </div>
        
        <!-- ソリティア -->
        <div id="solitaire" class="rule-content-box">
            <div class="rule-section">
                <h3>♠️ ♥️ ♣️ ♦️ ソリティアのルール ♦️ ♣️ ♥️ ♠️</h3>
                
                <h4 style="color: #fce0ad; margin: 20px 0 8px 0; font-size: 1.4rem;">🎯 ゲームの目的</h4>
                <p style="margin-bottom: 25px; font-size: 1.25rem;">組札エリアに「A」から「K」まですべて重ねること！</p>

                <h4 style="color: #fce0ad; margin: 20px 0 8px 0; font-size: 1.4rem;">🕹️ 基本のルール</h4>
                <div style="padding-left: 0.5rem; line-height: 1.7; font-size: 1.25rem;">
                    <p style="margin: 0 0 10px 0;">1. 「赤」と「黒」を交互に、数字が1つずつ小さくなるように重ねます。</p>
                    <p style="margin: 0 0 10px 0;">2. 裏向きのカードは、上のカードを動かすとめくれます。</p>
                    <p style="margin: 0 0 10px 0;">3. 動かせるカードがなくなったら、山札からカードをめくります。</p>
                    <p style="margin: 0 0 10px 0;">4. めくったカードは、場札に移動するか、組札エリアへ送ることができます。</p>
                    <p style="margin: 0 0 10px 0;">5. 場札の列が空いた場合は、<span style="color: #dfac6c; font-weight: bold; font-size: 1.25rem;">「K」</span>のカードのみ置くことができます。</p>
                    <p style="margin: 0 0 10px 0;">6. <span style="color: #dfac6c; font-weight: bold; font-size: 1.25rem;">Ａ(エース)</span>が出たら組札エリアに移し、同じマークで若い数字から順番に重ねていきます。</p>
                    <p style="margin: 0 0 10px 0;">7. 組札エリアには、同じマークのカードを「A → 2 → 3 → … → K」の順番で重ねます。</p>
                    <p style="margin: 0 0 25px 0;">8．すべてのカードを組札に重ねられたらゲームクリアです！<br>
                           ※ゲームが早く終わった方がランキング上位となります。
                       </span>
                    </p>
                </div>
            </div>
        </div>
        
        <!-- ブラックジャック -->
    	<div id="blackjack" class="rule-content-box">
    		<div class="rule-section">
        		<h3>♠️ ♥️ ♣️ ♦️ ブラックジャックのルール ♦️ ♣️ ♥️ ♠️</h3>
                
            	<h4 style="color: #fce0ad; margin: 20px 0 8px 0; font-size: 1.4rem;">🎯 ゲームの目的</h4>
            	<p style="margin-bottom: 25px; font-size: 1.25rem;">ディーラーの手札に勝ちながらチップを増やしてください！</p>         	
                <h4 style="color: #fce0ad; margin: 20px 0 8px 0; font-size: 1.4rem;">🕹️ 基本のルール</h4>
                <div style="padding-left: 0.5rem; line-height: 1.7; font-size: 1.25rem;">
                    <p style="margin: 0 0 10px 0;">1. まず掛け金を選択します。</p>
                    <p style="margin: 0 0 10px 0;">2. ディーラーとプレイヤーにそれぞれ２枚ずつカードが配られます。</p>
                    <p style="margin: 0 0 10px 0;">3. ディーラーの手札は１枚は伏せた状態で置かれます。</p>
                    <p style="margin: 0 0 10px 0;">4. ヒットを選択するとカードを１枚引く事が出来ます。</p>
                    <p style="margin: 0 0 10px 0;">5. 自分のカードの合計値が21に近づける様にカードを引きます。</p>
                    <p style="margin: 0 0 10px 0;">6. 21を超えるとバーストして負けになります。</p>
                    <p style="margin: 0 0 10px 0;">7. Aは1か11として扱われて、11、12、13は10として扱われます。</p>
                    <p style="margin: 0 0 10px 0;">8. スタンドを選択すると自分の番を終了します。</p>
                    <p style="margin: 0 0 10px 0;">9. プレイヤーはディーラーの手札がいくらになるかを予想しながらヒットやスタンドを選んで下さい。</p>
                    <p style="margin: 0 0 10px 0;">10.ディーラーは手札が16未満の間はカードを引き続けます。</p>
                    <p style="margin: 0 0 10px 0;">11.プレイヤーの手札がディーラーの手札より大きければプレイヤーの勝ちです。</p>
                    <p style="margin: 0 0 10px 0;">12.最終的一番チップが多かったプレイヤーの優勝です。</p>
                </div>
            </div>
        </div>

        <!-- ライアーダイス -->
          <div id="liarsdice" class="rule-content-box">
            <div class="rule-section">
                <h3>🎲 ライアーズダイスのルール 🎲</h3>
                
                <h4 style="color: #fce0ad; margin: 20px 0 8px 0; font-size: 1.4rem;">🎯 ゲームの目的</h4>
                <p style="margin-bottom: 25px; font-size: 1.25rem;">嘘を見抜きながら、最後までライフを残すこと！</p>

                <h4 style="color: #ff4757; margin: 20px 0 8px 0; font-size: 1.4rem;">❤️ ライフ</h4>
                <div style="background: rgba(255, 71, 87, 0.05); border: 1px solid rgba(255, 71, 87, 0.3); border-radius: 6px; padding: 20px; line-height: 1.7; font-size: 1.25rem; margin-bottom: 25px;">
                    <p style="margin: 0 0 10px 0;">各プレイヤーはゲーム開始時に2ライフを持っています。</p>
                    <div style="font-size: 1.4rem; font-weight: bold; color: #e0e0e0; letter-spacing: 4px; background: rgba(0,0,0,0.2); padding: 10px; border-radius: 4px; text-align: center; margin: 12px 0;">
                        『2 → 1 → 0』
                    </div>
				とライフが減少し、0になった時点でゲームから脱落します。
                </div>

                <h4 style="color: #fce0ad; margin: 20px 0 8px 0; font-size: 1.4rem;">🕹️ 基本のルール</h4>
                <div style="padding-left: 0.5rem; line-height: 1.7; font-size: 1.25rem;">
                    <p style="margin: 0 0 10px 0;">1. 開始時、1人5個ずつサイコロを持っています（ゲーム中、サイコロの数は常に5個のままです）。</p>
                    <p style="margin: 0 0 10px 0;">2. 全員一斉に5個のサイコロを振ります（自分だけが見える状態になります）。</p>
                    <p style="margin: 0 0 10px 0;">3. 1人ずつ「〇の目が〇個ある」と宣言していきます。</p>
                    <p style="margin: 0 0 10px 0;">4. 前のプレイヤーよりも、個数を増やすか、同じ個数の場合は数字を大きくして宣言します。</p>
                    <p style="margin: 0 0 10px 0;">5. その宣言が嘘だと思ったら、「ライアボタン」を押してダウトを宣言します。</p>
                    <p style="margin: 0 0 10px 0;">6. ダウトが宣言されたら、全員のサイコロをオープンにして公開します。</p>
                    <p style="margin: 0 0 10px 0;">7. 直前の宣言で指定された数字の個数を確認します。宣言された個数以上存在していなかった場合は、直前に宣言したプレイヤーのライフを1つ減らします。</p>
                    <p style="margin: 0 0 10px 0;">8. 宣言が正しかった場合は、ダウトを宣言したプレイヤーのライフを1つ減らします。</p>
                    <p style="margin: 0 0 0 0;">9. ライフが0になったプレイヤーは負けとなり、最後の一人になるまで続け、順位をつけます。</p>
                </div>
            </div>
        </div>
        <div class="back-btn-container" style="border-top: none; padding-top: 0; margin-top: 20px;">
   			<a href="javascript:window.close();" class="back-btn">戻る</a>
		</div>
    </div>
    
		<div id="scrollTopBtn" class="scroll-top-btn" onclick="scrollToTop()">▲</div>
    		<!-- タブとコンテンツを確実に切り替えるスクリプト -->
    		<script>
        function switchGame(gameId, clickedElement) {
            // 全ての説明文ボックスを隠す
            const contents = document.querySelectorAll('.rule-content-box');
            contents.forEach(content => content.classList.remove('active'));
            
            // 全てのタブボタンの選択状態を解除
            const buttons = document.querySelectorAll('.rule-tab-btn');
            buttons.forEach(btn => btn.classList.remove('active'));
            
            // クリックされたものだけを有効化
            document.getElementById(gameId).classList.add('active');
            clickedElement.classList.add('active');
        }
        	const scrollTopBtn = document.getElementById("scrollTopBtn");

        	window.onscroll = function() {
            // 200px 以上下にスクロールしたらボタンを表示、上に戻ったら非表示
            if (document.body.scrollTop > 200 || document.documentElement.scrollTop > 200) {
                scrollTopBtn.classList.add("show");
            } else {
                scrollTopBtn.classList.remove("show");
            }
        };
        // クリックしたときに画面の一番上までスムーズに戻る
        function scrollToTop() {
            window.scrollTo({
                top: 0,
                behavior: "smooth"
            });
        }
    </script>
</body>
</html>