<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>ブラックジャック - 最終結果発表</title>
<link rel="stylesheet" href="css/solitaire.css">
</head>
<body>

    <!-- 金色グラデーションの共通ロゴ -->
    <h1 class="logo-casino">FINAL RESULT</h1>
    
    <div class="menu-container">
        <h2>🎉 ゲーム終了！最終結果 🎉</h2>
        <p style="color: #e0e0e0; font-size: 15px; margin-bottom: 25px;">
            全 ${BlackjackSession.maxRounds} ラウンドが終了しました。<br>
            最終的なチップの獲得結果は以下の通りです！
        </p>

        <!-- 【JSP練習用拡張】全員の中で最も多いチップ数をあらかじめ計算して保持するロジック -->
        <c:set var="maxChips" value="0" />
        <c:forEach var="i" begin="0" end="${BlackjackSession.userCount - 1}">
            <c:if test="${BlackjackSession.userChips.get(i) > maxChips}">
                <c:set var="maxChips" value="${BlackjackSession.userChips.get(i)}" />
            </c:if>
        </c:forEach>

        <!-- ソリティアのランキングテーブルスタイルを流用 -->
        <div class="ranking-section">
            <table class="ranking-table">
                <thead>
                    <tr>
                        <th>結果</th>
                        <th>プレイヤー</th>
                        <th>最終所持チップ</th>
                    </tr>
                </thead>
                <tbody>
                    <%-- チップの多い順にソートされたリストでループを回す --%>
                    <c:forEach var="player" items="${BlackjackSession.sortedResults}" varStatus="status">
                        <!-- ループの1回目（index=0）が最高チップ数になるため、そのチップ数を勝者判定の基準にする -->
                        <c:if test="${status.first}">
                            <c:set var="maxChips" value="${player.chips}" />
                        </c:if>
                        
                        <!-- 現在のプレイヤーのチップが最高チップ数と同じなら勝者と判定 -->
                        <c:set var="isWinner" value="${player.chips == maxChips}" />
                        
                        <tr>
                            <td>
                                <c:choose>
                                    <c:when test="${isWinner}">🏆 1位 (WINNER)</c:when>
                                    <c:otherwise>・ ${status.count}位</c:otherwise>
                                </c:choose>
                            </td>
                            <td style="font-weight: bold; color: ${isWinner ? '#ffcc00' : 'white'};">
                                <%-- 元のインデックス（originalIndex）が0ならログインユーザー --%>
                                <c:choose>
                                    <c:when test="${player.originalIndex == 0}">
                                        <c:out value="${sessionScope.loginUser.userName}" default="プレイヤー 1" />
                                    </c:when>
                                    <c:otherwise>
                                        プレイヤー ${player.originalIndex + 1}
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td class="time-display" style="font-size: 16px; color: ${isWinner ? '#ffcc00' : '#e0e0e0'};">
                                <fmt:formatNumber value="${player.chips}" pattern="#,###"/> 枚
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>

        <!-- 再戦・戻るためのコントロール -->
        <div style="margin-top: 30px; display: flex; flex-direction: column; gap: 15px;">
            <!-- もう一度遊ぶ -->
            <form action="BlackjackServlet" method="get">
                <!-- 【修正】サーブレットのセッションクリアロジックを動かすパラメータを追加 -->
                <input type="hidden" name="menu" value="true">
                <button type="submit" class="btn-start">もう一度遊ぶ</button>
            </form>
            
            <div class="back-link">
                <a href="MainServlet">トップへ戻る</a>
            </div>
        </div>
    </div>

</body>
</html>