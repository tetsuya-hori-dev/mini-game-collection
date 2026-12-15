<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>

<html lang="ja">

<head>

<meta charset="UTF-8">

<title>ライアーズダイス - プレイ画面</title>


<link
    rel="stylesheet"
    href="${pageContext.request.contextPath}/css/liarsDice.css"
>


<style>

    /* ========================================
       メッセージ表示
       ======================================== */
    .alert {

        padding: 12px;

        border-radius: 8px;

        margin-bottom: 20px;

        width: 100%;

        text-align: center;

        font-weight: bold;

        box-sizing: border-box;
    }


    .alert-error {

        background:
            rgba(211, 47, 47, 0.2);

        color:
            #ff5252;

        border:
            1px solid #ff5252;
    }


    .alert-info {

        background:
            rgba(255, 215, 0, 0.2);

        color:
            #ffd700;

        border:
            1px solid #ffd700;
    }



    /* ========================================
       現在のゲーム状態
       ======================================== */
    .status-text {

        color:
            #ffffff;

        margin-bottom:
            20px;

        font-size:
            16px;

        text-align:
            center;

        line-height:
            1.6;
    }


    .highlight {

        color:
            #FBF5B7;

        font-weight:
            bold;

        font-size:
            1.2em;
    }



    /* ========================================
       プレイヤーのライフ表示
       ======================================== */
    .player-lives {

        display:
            flex;

        gap:
            10px;

        justify-content:
            center;

        flex-wrap:
            wrap;

        margin-bottom:
            20px;

        list-style:
            none;

        padding:
            0;
    }


    .player-lives li {

        background:
            rgba(0,0,0,0.6);

        padding:
            8px 15px;

        border-radius:
            20px;

        border:
            1px solid
            rgba(255, 215, 0, 0.5);

        color:
            #fff;

        font-size:
            14px;
    }



    /* ========================================
       ランキング表示
       ======================================== */
    .ranking-box {

        background:
            rgba(0, 0, 0, 0.7);

        border:
            2px solid #ffd700;

        border-radius:
            15px;

        padding:
            25px;

        width:
            100%;

        text-align:
            center;

        margin-bottom:
            20px;

        box-sizing:
            border-box;

        box-shadow:
            0 0 20px
            rgba(255, 215, 0, 0.2);
    }


    .ranking-title {

        color:
            #ffd700;

        font-size:
            24px;

        margin:
            0 0 15px 0;

        border-bottom:
            1px solid
            rgba(255, 215, 0, 0.5);

        padding-bottom:
            10px;
    }


    .ranking-list {

        list-style:
            none;

        padding:
            0;

        margin:
            0;

        line-height:
            2.2;
    }


    .rank-winner {

        color:
            #FBF5B7;

        font-weight:
            bold;

        font-size:
            22px;

        text-shadow:
            0 0 10px
            rgba(255, 215, 0, 0.5);
    }


    .rank-loser {

        color:
            #888;

        font-size:
            16px;

        text-decoration:
            line-through;
    }



    /* ========================================
       戻るリンクを並べるエリア
       ======================================== */
    .return-links {

        margin-top:
            15px;

        display:
            flex;

        justify-content:
            center;

        align-items:
            center;

        gap:
            20px;

        flex-wrap:
            wrap;
    }


    .return-link {

        color:
            #999;

        text-decoration:
            none;

        font-size:
            13px;

        border-bottom:
            1px solid #999;

        padding-bottom:
            2px;
    }


    .return-link:hover {

        color:
            #ffd700;

        border-color:
            #ffd700;
    }

</style>

</head>



<body>


    <!-- ========================================
         ヘッダー
         ======================================== -->
    <div class="header-container">


        <h1 class="logo-casino">

            LIAR'S DICE

        </h1>



        <div class="header-right">


            <div class="user-status">

                <span class="user-name">

                    noob

                </span>

            </div>


        </div>


    </div>



    <!-- ========================================
         ゲーム全体
         ======================================== -->
    <div class="game-main-layout">


        <div class="game-container">



            <!-- ========================================
                 エラーメッセージ
                 ======================================== -->
            <c:if test="${not empty errorMessage}">

                <div class="alert alert-error">

                    ${errorMessage}

                </div>

            </c:if>



            <!-- ========================================
                 判定結果
                 ======================================== -->
            <c:if test="${not empty resultMessage}">

                <div class="alert alert-info">

                    【判定結果】
                    ${resultMessage}

                </div>

            </c:if>



            <!-- ========================================
                 全プレイヤーのライフ
                 ======================================== -->
            <ul class="player-lives">


                <c:forEach
                    var="entry"
                    items="${liarsDiceGame.playerLives}"
                >

                    <li>

                        ${entry.key}:
                        ❤️
                        ${entry.value}

                    </li>

                </c:forEach>


            </ul>



            <!-- ========================================
                 CPUの行動ログ
                 ======================================== -->
            <c:if test="${not empty cpuActionLogs}">


                <div
                    class="bid-panel"
                    style="
                        width: 100%;
                        max-width: 600px;
                        padding: 15px;
                    "
                >


                    <h4
                        style="
                            margin: 0 0 10px 0;
                            color: #ffd700;
                            font-size: 14px;
                        "
                    >

                        🤖 アクション履歴

                    </h4>



                    <ul
                        style="
                            margin: 0;
                            padding-left: 20px;
                            color: #eceff1;
                            font-size: 13px;
                            text-align: left;
                        "
                    >


                        <c:forEach
                            var="log"
                            items="${cpuActionLogs}"
                        >

                            <li>

                                ${log}

                            </li>

                        </c:forEach>


                    </ul>


                </div>


            </c:if>



            <!-- ========================================
                 相手エリア
                 ======================================== -->
            <div class="player-area">


                <h3 class="area-title">

                    Opponents

                </h3>



                <div class="dice-container">


                    <div class="dice-cup"></div>


                </div>


            </div>



            <!-- ========================================
                 現在の宣言・ゲーム操作
                 ======================================== -->
            <div
                class="bid-panel"
                style="
                    width: 100%;
                    max-width: 600px;
                "
            >


                <!-- ========================================
                     現在の状態
                     ======================================== -->
                <div class="status-text">


                    現在のターン:

                    <span class="highlight">

                        ${liarsDiceGame.currentTurnUser}

                    </span>


                    <br>


                    現在の宣言:


                    <c:choose>

                        <%-- 宣言が存在する場合 --%>
                        <c:when
                            test="${liarsDiceGame.currentBidCount > 0}"
                        >


                            <span class="highlight">

                                ${liarsDiceGame.lastBidUser}

                            </span>


                            が


                            <strong>

                                ${liarsDiceGame.currentBidCount}
                                個

                            </strong>


                            の


                            <strong>

                                [
                                ${liarsDiceGame.currentBidValue}
                                ]

                            </strong>


                            と宣言中


                        </c:when>


                        <%-- まだ宣言がない場合 --%>
                        <c:otherwise>


                            （まだ宣言はありません）


                        </c:otherwise>


                    </c:choose>


                </div>



                <c:choose>


                    <%-- ========================================
                         ゲーム終了時
                         ======================================== --%>
                    <c:when test="${liarsDiceGame.finished}">


                        <div class="ranking-box">


                            <h3 class="ranking-title">

                                🏆 最終結果 🏆

                            </h3>



                            <ul class="ranking-list">


                                <%-- 生存者＝勝者 --%>
                                <c:forEach
                                    var="entry"
                                    items="${liarsDiceGame.playerLives}"
                                >


                                    <c:if
                                        test="${entry.value > 0}"
                                    >


                                        <li class="rank-winner">

                                            🥇 WINNER:
                                            ${entry.key}

                                            (
                                            ❤️残り:
                                            ${entry.value}
                                            )

                                        </li>


                                    </c:if>


                                </c:forEach>



                                <%-- 脱落者 --%>
                                <c:forEach
                                    var="entry"
                                    items="${liarsDiceGame.playerLives}"
                                >


                                    <c:if
                                        test="${entry.value <= 0}"
                                    >


                                        <li class="rank-loser">

                                            💀 脱落:
                                            ${entry.key}

                                        </li>


                                    </c:if>


                                </c:forEach>


                            </ul>


                        </div>



                        <!-- ========================================
                             ゲーム終了後のボタン
                             ======================================== -->
                        <div
                            class="action-area"
                            style="
                                display: flex;
                                justify-content: center;
                                align-items: center;
                                gap: 15px;
                                flex-wrap: wrap;
                            "
                        >


                            <!-- ライアーズダイスをもう一度遊ぶ -->
                            <a
                                href="${pageContext.request.contextPath}/LiarsDiceServlet"
                                class="btn-game btn-primary"
                                style="
                                    text-decoration: none;
                                    display: inline-block;
                                "
                            >

                                もう一度遊ぶ

                            </a>



                            <!-- 全ゲーム一覧へ戻る -->
                            <a
                                href="${pageContext.request.contextPath}/MainServlet"
                                class="btn-game btn-primary"
                                style="
                                    text-decoration: none;
                                    display: inline-block;
                                "
                            >

                                ゲーム一覧に戻る

                            </a>


                        </div>


                    </c:when>



                    <%-- ========================================
                         ゲーム継続中
                         ======================================== --%>
                    <c:otherwise>


                        <div
                            style="
                                display: flex;
                                flex-direction: column;
                                gap: 15px;
                                width: 100%;
                                align-items: center;
                            "
                        >



                            <!-- ========================================
                                 コール（宣言）フォーム
                                 ======================================== -->
                            <form
                                action="${pageContext.request.contextPath}/LiarsDiceServlet"
                                method="post"
                                style="
                                    display: flex;
                                    flex-direction: column;
                                    align-items: center;
                                    gap: 15px;
                                "
                            >


                                <input
                                    type="hidden"
                                    name="action"
                                    value="bid"
                                >



                                <div class="bid-controls">


                                    <input
                                        type="number"
                                        name="count"
                                        class="bid-input"
                                        min="1"
                                        max="30"
                                        value="${liarsDiceGame.currentBidCount == 0 ? 1 : liarsDiceGame.currentBidCount}"
                                        required
                                    >


                                    <span
                                        style="
                                            color: #ffd700;
                                        "
                                    >

                                        個の

                                    </span>



                                    <select
                                        name="value"
                                        class="bid-input"
                                        style="
                                            width: auto;
                                        "
                                    >

                                        <option value="1">
                                            ⚀ (1)
                                        </option>

                                        <option value="2">
                                            ⚁ (2)
                                        </option>

                                        <option value="3">
                                            ⚂ (3)
                                        </option>

                                        <option value="4">
                                            ⚃ (4)
                                        </option>

                                        <option value="5">
                                            ⚄ (5)
                                        </option>

                                        <option value="6">
                                            ⚅ (6)
                                        </option>

                                    </select>


                                </div>



                                <div class="action-area">


                                    <button
                                        type="submit"
                                        class="btn-game btn-primary"
                                    >

                                        コール (Raise)

                                    </button>


                                </div>


                            </form>



                            <!-- ========================================
                                 ダウト
                                 ======================================== -->
                            <c:if
                                test="${liarsDiceGame.currentBidCount > 0}"
                            >


                                <form
                                    action="${pageContext.request.contextPath}/LiarsDiceServlet"
                                    method="post"
                                    style="
                                        width: 100%;
                                        display: flex;
                                        justify-content: center;
                                        margin-top: 5px;
                                    "
                                >


                                    <input
                                        type="hidden"
                                        name="action"
                                        value="challenge"
                                    >



                                    <button
                                        type="submit"
                                        class="btn-game btn-danger"
                                    >

                                        ダウト！ (Liar!)

                                    </button>


                                </form>


                            </c:if>


                        </div>


                    </c:otherwise>


                </c:choose>


            </div>



            <!-- ========================================
                 自分のダイス
                 ======================================== -->
            <div class="player-area">


                <h3 class="area-title">

                    You

                </h3>



                <div class="dice-container">


                    <c:forEach
                        var="dice"
                        items="${liarsDiceGame.getPlayerDices('noob')}"
                    >


                        <div class="dice">


                            <c:choose>

                                <c:when test="${dice == 1}">
                                    ⚀
                                </c:when>

                                <c:when test="${dice == 2}">
                                    ⚁
                                </c:when>

                                <c:when test="${dice == 3}">
                                    ⚂
                                </c:when>

                                <c:when test="${dice == 4}">
                                    ⚃
                                </c:when>

                                <c:when test="${dice == 5}">
                                    ⚄
                                </c:when>

                                <c:when test="${dice == 6}">
                                    ⚅
                                </c:when>

                                <c:otherwise>
                                    ${dice}
                                </c:otherwise>

                            </c:choose>


                        </div>


                    </c:forEach>


                </div>


            </div>



            <!-- ========================================
                 ゲーム途中の戻るリンク
                 ======================================== -->
            <div class="return-links">


                <!-- CPU人数選択へ戻る -->
                <a
                    href="${pageContext.request.contextPath}/LiarsDiceServlet"
                    class="return-link"
                >

                    ゲームを中断して
                    ライアーズダイスメニューに戻る

                </a>



                <!-- 全ゲーム一覧へ戻る -->
                <a
                    href="${pageContext.request.contextPath}/MainServlet"
                    class="return-link"
                >

                    ゲームを中断して
                    ゲーム一覧に戻る

                </a>


            </div>


        </div>


    </div>


</body>

</html>