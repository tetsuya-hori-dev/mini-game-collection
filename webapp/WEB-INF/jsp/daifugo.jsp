<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ page import="model.TrumpCard" %>
<%@ page import="model.Daifugo" %>

<%
    Daifugo game = (Daifugo) session.getAttribute("game");

    List<TrumpCard> realHand = new ArrayList<>();
    List<TrumpCard> fieldCards = new ArrayList<>();
    java.util.Map<String, Boolean> passFlags = new java.util.HashMap<>();
    List<String> rankings = new ArrayList<>();
    boolean isLock = false;
    boolean isRevolution = false;
    
    String errorMsg = (String) request.getAttribute("errorMsg");
    if (errorMsg == null) {
        errorMsg = (String) request.getAttribute("errorMessage");
    }
    
model.User currentUser = (model.User) session.getAttribute("loginUser");
    String myName = (currentUser != null) ? currentUser.getUserName() : "あなた";
    if (game != null) {
        realHand = game.getHands().get(myName);
        fieldCards = game.getFieldCards();
        passFlags = game.getPassFlags();
        rankings = game.getRankings();
        isLock = game.isLock();
        isRevolution = game.isRevolution();
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>大富豪ゲーム画面</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/daifugo.css">
<style>
</style>
</head>
<body>


<div class="header-container">
    <h1 class="logo-casino">大富豪</h1>
</div>

<%
    Boolean prevLock = (Boolean) session.getAttribute("prev_isLock");
    Boolean prevRev = (Boolean) session.getAttribute("prev_isRevolution");
    if (prevLock == null) prevLock = false;
    if (prevRev == null) prevRev = false;

    boolean justLocked = !prevLock && isLock;
    boolean justRev = !prevRev && isRevolution;        
    boolean justRevBack = prevRev && !isRevolution;    

    session.setAttribute("prev_isLock", isLock);
    session.setAttribute("prev_isRevolution", isRevolution);
    
    errorMsg = (String) request.getAttribute("errorMessage");
    
    @SuppressWarnings("unchecked")
    List<String> notifiedWinners = (List<String>) session.getAttribute("notified_winners");
    if (notifiedWinners == null) {
        notifiedWinners = new ArrayList<>();
    }

    String latestWinner = null;
    boolean justWon = false;

    if (rankings != null) {
        for (String rUser : rankings) {
            if (!notifiedWinners.contains(rUser)) {
                latestWinner = rUser;
                justWon = true;
                notifiedWinners.add(rUser);
                break; 
            }
        }
    }
    session.setAttribute("notified_winners", notifiedWinners);
%>

<!-- 右上のヘッダーメニュー -->
<div class="header-right">
   <%
    String loginName = "TANAKA";
    String userIcon = "typhoon.png"; // 初期値に拡張子を付ける
    model.User loginUser = (model.User) session.getAttribute("loginUser");
    
    //currentUser ではなく loginUser で判定するように修正
    if (loginUser != null) { 
        loginName = loginUser.getUserName();
        //取得したアイコン名に「.png」を合体させる
        userIcon = loginUser.getIconId() + ".png"; 
    }
  %>
  <div class="user-status">
    <img src="/tanakanoasobitaizen/images/<%= userIcon %>" alt="User Avatar" class="user-avatar">
    <div class="user-name"><%= loginName %> さんログイン中</div>
  </div>
  <button class="menu-trigger" id="menuTrigger" onclick="toggleMenu(event)">
    <span></span><span></span><span></span>
  </button>
  <ul class="dropdown-menu" id="dropdownMenu">
   <li class="dropdown-item" style="display: flex; align-items: center; width: 100%;">
    <form action="MainServlet" method="GET" style="margin: 0; width: 100%; display: block;">
      <input type="hidden" name="action" value="back">

      <button type="submit" class="dropdown-link" style="background: none; border: none; padding: 10px 16px; margin: 0; width: 100%; text-align: left; cursor: pointer; font-family: inherit; font-size: inherit; color: inherit; display: block; box-sizing: border-box;">
        トップに戻る
      </button>
    </form>
    </li>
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

  <% if (game != null) { %>
    <!-- ゲームメインレイアウト -->
      <div class="game-main-layout">
      
      <% 
      int totalPlayersCount = (game != null && game.getPlayers() != null) ? game.getPlayers().size() : 4;
      boolean isGameFinished = (rankings != null && rankings.size() >= totalPlayersCount) 
                            || (game != null && "".equals(game.getCurrentTurnUser()));
      if (isGameFinished) {
      %>
        <div class="gameover-overlay" style="position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; z-index: 9999; display: flex; justify-content: center; align-items: center; background: url('images/okane.png') no-repeat center center / cover;">
          <div class="gameover-card">
            <h2 style="font-size: 28px; color: #ffeb3b; margin-top: 0; margin-bottom: 20px; text-shadow: 0 2px 4px rgba(0,0,0,0.5);">👑 試合終了！ 最終結果 👑</h2>
            
            <%
                int myRankIdx = rankings.indexOf(myName);
                if (myRankIdx != -1) {
                	 String myTitle = "平民";
                     String myColor = "#ffffff";
                     if (myRankIdx == 0) { myTitle = "大富豪"; myColor = "#ffeb3b"; }
                     else if (myRankIdx == 1) { myTitle = "富豪"; myColor = "#e0f7fa"; }
                     else if (myRankIdx == totalPlayersCount - 2) { myTitle = "貧民"; myColor = "#d7ccc8"; }
                     else if (myRankIdx == totalPlayersCount - 1) { myTitle = "大貧民"; myColor = "#ff8a80"; }
             %>
                <div style="background: rgba(255,255,255,0.15); padding: 8px 15px; border-radius: 8px; margin-bottom: 20px; text-align: center; border: 1px solid <%= myColor %>;">
                    <span style="font-size: 16px; color: #ffffff;">あなたは </span>
                    <span style="font-size: 20px; font-weight: bold; color: <%= myColor %>;">【<%= myTitle %>】</span>
                    <span style="font-size: 16px; color: #ffffff;"> でした！</span>
                </div>
            <% } %>
            <!-- ランキングボックス表示 -->
            <div style="display: flex; flex-direction: column; gap: 10px; margin-bottom: 25px;">
              <% 
                for (int i = 0; i < rankings.size(); i++) {
                    String pName = rankings.get(i);
                    String titleName = "平民";
                    String rankColor = "#ffffff";
                    
                    if (i == 0) { titleName = "大富豪"; rankColor = "#ffeb3b"; }
                    else if (i == 1) { titleName = "富豪"; rankColor = "#e0f7fa"; }
                    else if (i == totalPlayersCount - 2) { titleName = "貧民"; rankColor = "#d7ccc8"; }
                    else if (i == totalPlayersCount - 1) { titleName = "大貧民"; rankColor = "#ff8a80"; }
                    
                    // 順位アイコンの設定
                    String rIcon = "👀";
                    if (i == 0) rIcon = "👑";
                    else if (i == 1) rIcon = "🥈";
                    else if (i == totalPlayersCount - 2) rIcon = "🥉";
                    else if (i == totalPlayersCount - 1) rIcon = "💦";
              %>
                  <div style="display: flex; justify-content: space-between; align-items: center; background: rgba(255,255,255,0.08); padding: 10px 20px; border-radius: 10px; border: 1px solid rgba(255,255,255,0.15);">
                    <span style="font-size: 18px; font-weight: bold; color: <%= rankColor %>;"><%= rIcon %> 第<%= i + 1 %>位（<%= titleName %>）</span>
                    <span style="font-size: 18px; font-weight: bold;"><%= pName %></span>
                  </div>
              <% 
                } 
              %>
            </div>

            <form action="DaifugoServlet" method="POST" style="text-align: center; width: 100%; margin: 0; padding: 0;">
              <button type="submit" name="action" value="restart" class="btn btn-submit" style="font-size: 18px; padding: 12px 30px; width: auto; min-width: 240px; cursor: pointer;">もう一度プレイする</button>
            </form>
            <form action="MainServlet" method="GET" style="text-align: center; margin: 12px 0 0 0; padding: 0; width: 100%;">
              <input type="hidden" name="action" value="back">              
              <button type="submit" class="btn btn-pass" style="font-size: 16px; padding: 10px 30px; width: auto; min-width: 190px; cursor: pointer; opacity: 0.85; border-radius: 25px; box-sizing: border-box;">
                トップに戻る
              </button>
            </form>
          </div>
        </div>

      <% } else if (justWon && latestWinner != null) { 
          int winIdx = rankings.indexOf(latestWinner);
          if (winIdx == -1) winIdx = 0;
          String winTitle = "";
          String winClass = "";
          String rankIcon = "";
          String winTitleColor = "";
          
          if (winIdx == 0) { winTitle = "大富豪"; winClass = "epic-win-daifugo"; rankIcon = "👑"; } 
          else if (winIdx == 1) { winTitle = "富豪"; winClass = "epic-win-fugou"; rankIcon = "🥈"; } 
          else if (winIdx == totalPlayersCount - 2) { winTitle = "貧民"; winClass = "epic-win-hinmin"; rankIcon = "🥉"; } 
          else if (winIdx == totalPlayersCount - 1) { winClass = "epic-win-daihinmin"; winTitle = "大貧民"; rankIcon = "💦"; }
          else {
              winTitle = "平民"; winClass = "epic-win-heimin"; rankIcon = "👀"; winTitleColor = "#ffffff"; 
          }
			String namePart = myName.equals(latestWinner) ? "おめでとうございます！" : latestWinner + " さんが";
          	String prefixText = myName.equals(latestWinner) ? "あなたが" : "";
          	String suffixText = myName.equals(latestWinner) ? "になりました！" : "であがりました！";
      %>
          <div class="epic-popup-overlay">
            <div class="epic-popup-box <%= winClass %>" style="flex-wrap: wrap; justify-content: center;">
              
              <div style="display: flex; justify-content: center; flex-basis: 100%; align-items: center; white-space: nowrap;">
                <span style="margin-right: 4px;">🎉</span>
                <% for (char c : namePart.toCharArray()) { %><span><%= c %></span><% } %>
              </div>
              
              <div style="display: flex; justify-content: center; flex-basis: 100%; align-items: center; white-space: nowrap;">
                <span style="margin-right: 4px;"><%= rankIcon %></span>
                
                <% if (!prefixText.isEmpty()) { 
                     for (char c : prefixText.toCharArray()) { %><span><%= c %></span><% } 
                   } %>
                
                <span>【</span>
                <% for (char c : winTitle.toCharArray()) { %><span><%= c %></span><% } %>
                <span>】</span>
                
                <% for (char c : suffixText.toCharArray()) { %><span><%= c %></span><% } %>
              </div>
              
            </div>
          </div>

 <% } else if (game != null && game.isJustRevAndEight()) { %>
          <div class="epic-popup-overlay">
            <div class="epic-popup-box epic-rev-eight">
              <span>⚡</span>
              <% for (char c : "8切り＆革命 発動！".toCharArray()) { %><span><%= c %></span><% } %>
              <span>⚡</span>
            </div>
          </div>

<% } else if (game != null && game.isSpade3Cut) { %>
          <div class="epic-popup-overlay">
            <div class="epic-popup-box epic-spade3">
              <span>♠</span>
              <% for (char c : "スぺ3返し！！".toCharArray()) { %><span><%= c %></span><% } %>
              <span>♠</span>
            </div>
          </div>

      <% } else if (errorMsg != null && !errorMsg.isEmpty()) { %>
          <div class="epic-popup-overlay">
            <div class="epic-popup-box epic-error" style="flex-wrap: wrap; justify-content: center;">
              <span style="margin-right: 4px;">⚠️</span>
              <div style="display: flex; justify-content: center; flex-basis: 100%; align-items: center; white-space: nowrap;">
                <% for (char c : errorMsg.toCharArray()) { %><span><%= c %></span><% } %>
              </div>
            </div>
          </div>
      <% } else if (request.getAttribute("isPassError") != null) { %>
          <div class="epic-popup-overlay">
            <div class="epic-popup-box epic-error" style="flex-wrap: wrap; justify-content: center;">
              <span>⚠️</span>
              <div style="display: flex; justify-content: center; flex-basis: 100%;">
                <% for (char c : "場にカードが出ていない時は".toCharArray()) { %><span><%= c %></span><% } %>
              </div>
              <div style="display: flex; justify-content: center; flex-basis: 100%;">
                <% for (char c : "パスできません！".toCharArray()) { %><span><%= c %></span><% } %>
              </div>
            </div>
          </div>

      <% } else if (game != null && game.isEightCut) { %>
          <div class="epic-popup-overlay">
            <div class="epic-popup-box epic-eight">
              <span>✂️</span><span>8</span><span>切</span><span>り</span><span>発</span><span>動</span><span>！</span><span>！</span><span>✂️</span>
            </div>
          </div>

      <% } else if (justRev) { %>
          <div class="epic-popup-overlay">
            <div class="epic-popup-box epic-revolution">
              <span>💥</span><span>革</span><span>命</span><span>発</span><span>動</span><span>！</span><span>！</span><span>💥</span>
            </div>
          </div>

      <% } else if (justRevBack) { %>
          <div class="epic-popup-overlay">
            <div class="epic-popup-box epic-rev-back">
              <span>🔄</span><span>革</span><span>命</span><span>返</span><span>し</span><span>！</span><span>！</span><span>🔄</span>
            </div>
          </div>

      <% } else if (justLocked) { %>
          <div class="epic-popup-overlay">
            <div class="epic-popup-box epic-lock">
              <span>🔒</span><span>縛</span><span>り</span><span>発</span><span>生</span><span>！</span><span>🔒</span>
            </div>
          </div>
      <% } %>

      <!-- 各プレイヤーの手番バー ＆ 状態変化バー -->
      <%
        if (game.getPlayers() != null) {
            List<model.Player> currentPlayers = game.getPlayers();
      %>
          <div style="display: flex; justify-content: center; align-items: stretch; gap: 12px; margin: 6px 0; width: 100%; max-width: 950px; box-sizing: border-box;">
              
              <div style="flex: 1; background: rgba(0,0,0,0.45); padding: 10px 14px; border-radius: 14px; display: flex; align-items: center; justify-content: space-around; flex-wrap: wrap; gap: 8px; border: 1px solid rgba(255,255,255,0.2); box-shadow: 0 4px 12px rgba(0,0,0,0.3);">
                  <div style="font-size: 18px; font-weight: bold; opacity: 0.8; margin-right: 2px;">順<br>番</div>
                  <%
                  for (model.Player p : currentPlayers) {
                      String pName = p.getName();
                      boolean isYou = myName.equals(pName);
                      boolean isThisTurn = pName.equals(game.getCurrentTurnUser());
                      boolean isPassed = passFlags != null && Boolean.TRUE.equals(passFlags.get(pName));
                      int pHandSize = game.getHands().get(pName) != null ? game.getHands().get(pName).size() : 0;
                      int rankIdx = rankings != null ? rankings.indexOf(pName) : -1;

                      String pIconFile = "images/typhoon.png"; // デフォルト値
                      if (isYou) {
                          loginUser = (model.User) session.getAttribute("loginUser");
                          if (loginUser != null && loginUser.getIconId() != null) {
                              // 周りのプレイヤーと同じく「images/ID.png」の形に綺麗に組み立てる
                              pIconFile = "images/" + loginUser.getIconId() + ".png";
                          }
                      } else {
                          if ("ハリー".equals(pName)) { pIconFile = "images/fukurou.png"; } 
                          else if ("ロン".equals(pName)) { pIconFile = "images/schoolboy.png"; } 
                          else if ("ハーマイオニー".equals(pName)) { pIconFile = "images/kakuni.png"; } 
                          else if ("ヴォルデモート".equals(pName)) { pIconFile = "images/muchCoins.png"; } 
                          else { pIconFile = "images/typhoon.png"; }
                      }
                  %>
                      <div style="position: relative; overflow: hidden;
                                    background: <%= isThisTurn ? "rgba(255, 235, 59, 0.28)" : "rgba(255,255,255,0.08)" %>; 
                                    border: <%= isThisTurn ? "2px solid #ffeb3b" : "1px solid rgba(255,255,255,0.25)" %>; 
                                    padding: 8px 10px; border-radius: 10px; display: flex; flex-direction: column; align-items: center; gap: 4px; flex: 1; 
                                    min-width: 75px; max-width: 130px;
                                    box-shadow: <%= isThisTurn ? "0 0 10px rgba(255,235,59,0.6)" : "none" %>;">

                          
                          
                          <!-- アイコンと大ぶりの王冠（rankIdx == 0（1位）のときだけ） -->
                          <div style="position: relative; margin-top: 4px;">
                              <img src="<%= request.getContextPath() %>/<%= pIconFile %>" alt="<%= pName %>" 
     style="width: 40px; height: 40px; border-radius: 50%; border: 2px solid <%= isThisTurn ? "#ffeb3b" : "white" %>; object-fit: cover; background: rgba(255,255,255,0.1);">
                              <% if (rankIdx == 0) { %>
                                  <span style="position: absolute; top: -18px; left: 50%; transform: translateX(-50%); font-size: 22px; filter: drop-shadow(0 2px 4px rgba(0,0,0,0.8);">👑</span>
                              <% } %>
                          </div>

                          <div style="font-weight: bold; font-size: 13px; color: <%= isThisTurn ? "#ffeb3b" : "white" %>; text-align: center; white-space: nowrap;">
                              <%= isThisTurn ? "▶" : "" %><%= pName %>
                          </div>
                          
                          <div style="font-size: 11px; opacity: 0.9; text-align: center;"><%= pHandSize %>枚</div>

                          <div>
                              <% if (rankIdx != -1) { %>
                                  <span style="background-color: #ff9800; color: white; padding: 2px 6px; border-radius: 4px; font-size: 10px; font-weight: bold;">第<%= rankIdx + 1 %>位</span>
                              <% } else if (isPassed) { %>
                                  <span style="position: absolute; top: 5px; right: -25px; background-color: #d32f2f; color: white; padding: 4px 35px; font-size: 10px; font-weight: bold; transform: rotate(45deg); box-shadow: 0 2px 4px rgba(0,0,0,0.3); z-index: 5; letter-spacing: 0.5px;">&nbsp;&nbsp;PASS</span>
                              <% } else if (isThisTurn) { %>
                                  <span style="background-color: #2196f3; color: white; padding: 2px 6px; border-radius: 4px; font-size: 10px; font-weight: bold;">思考中</span>
                              <% } %>
                          </div>
                      </div>
                  <% } %>
              </div>

              <div style="background: rgba(0,0,0,0.45); padding: 8px 14px; border-radius: 14px; display: flex; align-items: center; gap: 8px; border: 1px solid rgba(255,255,255,0.2); box-shadow: 0 4px 12px rgba(0,0,0,0.3); justify-content: center;">
                  <div style="display: flex; flex-direction: column; gap: 5px; width: 100%; align-items: center;">
                      <div style="font-size: 15px; font-weight: bold; opacity: 0.6; letter-spacing: 0.05em;margin-bottom: 12px;">発動中ルール</div>
                      <div style="display: flex; gap: 6px; justify-content: center; width: 100%;">
                          <% if (isLock) { %>
                            <div class="status-badge-lock">🔒 縛り中</div>
                          <% } else { %>
                            <div class="status-badge-normal">縛りなし</div>
                          <% } %>

                          <% if (isRevolution) { %>
                            <div class="status-badge-rev">💥 革命中</div>
                          <% } else { %>
                            <div class="status-badge-normal">通常</div>
                          <% } %>
                      </div>
                  </div>
              </div>

          </div>
      <% } %>

     <!-- 場に出ているカードエリア -->
      <div style="width: 100%; text-align: center; display: flex; flex-direction: column; align-items: center;">
        <div style="font-size: 18px; opacity: 0.7; margin-bottom: 3px;">場に出ているカード</div>
        <div class="hand-container" id="game-field-container" style="margin: 0 auto; min-height: 125px; background: rgba(255,255,255,0.05); border-radius: 12px; padding: 8px; display: flex; justify-content: center; align-items: center;">
          <%
  		if (fieldCards == null || fieldCards.isEmpty()) {
      		if (game != null && game.isEightCut) {
	%>
          <!-- 【8切り発生時】出された本物のマークの数だけ「8」を並べて描画 -->
          <div id="ghost-eight-group" style="display: flex;">
              <% 
                  List<String> eSuits = game.eightSuits;
                  for (int k = 0; k < eSuits.size(); k++) {
                      String suitName = eSuits.get(k);
                      String fSuitSign = "";
                      if ("SPADE".equals(suitName)) fSuitSign = "♠";
                      else if ("HEART".equals(suitName)) fSuitSign = "♥";
                      else if ("DIAMOND".equals(suitName)) fSuitSign = "♦";
                      else if ("CLUB".equals(suitName)) fSuitSign = "♣";
                      else if ("JOKER".equals(suitName)) fSuitSign = "🃏";
              %>
                  <div class="card-label ghost-eight-card" data-suit="<%= fSuitSign %>" style="cursor: default; transform: none; box-shadow: 0 4px 8px rgba(0,0,0,0.4); margin: 0 4px; width: 75px; height: 110px; position: relative; left: 0; background: white; border-radius: 6px;">
                    <div class="card-corner">8<br><%= fSuitSign %></div>
                    <div class="card-center">
                      <span style="font-size: 38px;"><%= fSuitSign %></span>
                      <span style="font-size: 26px; font-weight: bold; margin-top: -4px;">8</span>
                    </div>
                  </div>
              <% 
                  } 
              %>
          </div>

		<%
      } else {
		%>
          <p style="opacity: 0.5; font-size: 13px; line-height: 100px; width: 100%; margin: 0;">場は流されました</p>
		<%
      } 

  } else {
                   // 通常の場札のループ描画処理
                   for (int i = 0; i < fieldCards.size(); i++) {
                      TrumpCard fCard = fieldCards.get(i);
                      String fSuitSign = "";
                      if ("SPADE".equals(fCard.getSuit())) fSuitSign = "♠";
                      else if ("HEART".equals(fCard.getSuit())) fSuitSign = "♥";
                      else if ("DIAMOND".equals(fCard.getSuit())) fSuitSign = "♦";
                      else if ("CLUB".equals(fCard.getSuit())) fSuitSign = "♣";
                      else if ("JOKER".equals(fCard.getSuit())) fSuitSign = "🃏";

                      String fNumberStr = String.valueOf(fCard.getNumber());
                      if (fCard.getNumber() == 1) fNumberStr = "A";
                      else if (fCard.getNumber() == 11) fNumberStr = "J";
                      else if (fCard.getNumber() == 12) fNumberStr = "Q";
                      else if (fCard.getNumber() == 13) fNumberStr = "K";
                      else if (fCard.getNumber() == 16) fNumberStr = "JK";
          %>
                      <div class="card-label" data-suit="<%= fSuitSign %>" style="cursor: default; transform: none; box-shadow: 0 4px 8px rgba(0,0,0,0.4); margin: 0 4px; width: 75px; height: 110px; position: relative; left: 0;">
                        <div class="card-corner"><%= fNumberStr %><br><%= fSuitSign %></div>
                        <div class="card-center">
                          <span style="font-size: 38px;"><%= fSuitSign %></span>
                          <span style="font-size: 26px; font-weight: bold; margin-top: -4px;"><%= fNumberStr %></span>
                        </div>
                      </div>
          <%
                }
            }
          %>
        </div>
      </div>

        <!-- プレイヤーの手札と操作フォーム -->
        <form action="DaifugoServlet" method="POST" style="margin-top: 8px; width: 100%; display: flex; flex-direction: column; align-items: center;">
          <input type="hidden" name="userName" value="<%= myName %>">
          
          <div class="area-title" style="margin-bottom: 3px; margin-top: 15px;">▽あなたの手札▽</div>
          
          <div class="my-hand-container">
          <%
            int totalCards = realHand.size();
            for (int i = 0; i < totalCards; i++) {
                TrumpCard card = realHand.get(i);
                
                double angle = 0;
                if (totalCards > 1) {
                    angle = (double)i / (totalCards - 1) * 30 - 15; 
                }
                double offsetY = Math.abs(angle) * 0.6; 

                String suitSign = "";
                if ("SPADE".equals(card.getSuit())) suitSign = "♠";
                else if ("HEART".equals(card.getSuit())) suitSign = "♥";
                else if ("DIAMOND".equals(card.getSuit())) suitSign = "♦";
                else if ("CLUB".equals(card.getSuit())) suitSign = "♣";
                else if ("JOKER".equals(card.getSuit())) suitSign = "🃏";

                String numberStr = String.valueOf(card.getNumber());
                if (card.getNumber() == 1) numberStr = "A";
                if (card.getNumber() == 11) numberStr = "J";
                if (card.getNumber() == 12) numberStr = "Q";
                if (card.getNumber() == 13) numberStr = "K";
                if (card.getNumber() == 16) numberStr = "JK";
          %>
            <input type="checkbox" name="selectedCardIndexes" value="<%= i %>" id="card_<%= i %>" class="card-checkbox">
            <label for="card_<%= i %>" class="card-label" data-suit="<%= suitSign %>" 
                   style="transform: rotate(<%= angle %>deg) translateY(-<%= offsetY %>px); z-index: <%= i %>;">
              <div class="card-corner"><%= numberStr %><br><%= suitSign %></div>
              <div class="card-center">
                <span style="font-size: 38px;"><%= suitSign %></span>
                <span style="font-size: 26px; font-weight: bold; margin-top: -4px;"><%= numberStr %></span>
              </div>
            </label>
          <% } %>
          </div>

          <% boolean isUserTurn = game != null && myName.equals(game.getCurrentTurnUser()); %>

          <div class="action-area">
            <button type="submit" name="action" value="submit" class="btn btn-submit" <%= !isUserTurn ? "disabled" : "" %>>カードを出す</button>
            <button type="submit" name="action" value="pass" class="btn btn-pass" <%= !isUserTurn ? "disabled" : "" %>>パス</button>
          </div>
        </form>
      </div>

    </div>
  <% } %>

  <!-- スタート画面用ボタン -->
  <%
      if (game == null) {
  %>
    <div style="position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; display: flex; flex-direction: column; justify-content: center; align-items: center; z-index: 9999; background: linear-gradient(rgba(0,0,0,0.3), rgba(0,0,0,0.3)), url('images/casinoTrump.png') no-repeat center center / cover;">
       <form action="DaifugoServlet" method="POST" style="text-align: center;">
        <div class="area-title" style="font-size: 26px; margin-bottom: 25px; font-weight: bold; color: white;">大富豪へようこそ！</div>
        
        <input type="hidden" name="action" value="start">
        
        <!-- 4人用と5人用のボタンを横並びで配置 -->
        <div style="display: flex; justify-content: center; gap: 20px; margin-bottom: 10px;">
          <button type="submit" name="playerCount" value="4" class="btn btn-submit" style="font-size: 20px; padding: 15px 40px; cursor: pointer; min-width: 180px;">4人で遊ぶ</button>
          <button type="submit" name="playerCount" value="5" class="btn btn-submit" style="font-size: 20px; padding: 15px 40px; cursor: pointer; min-width: 180px; background-color: #28a745; border-color: #28a745;">5人で遊ぶ</button>
        </div>
      </form>
      <form action="MainServlet" method="GET" style="text-align: center; margin: 15px 0 0 0; padding: 0;">
        <input type="hidden" name="action" value="back">
        <button type="submit" class="btn btn-pass" style="font-size: 16px; padding: 10px 45px; cursor: pointer; opacity: 0.85; border-radius: 25px;">トップへ戻る</button>
      </form>
    </div>
    </div>
  <% } %>

<!-- ❓ 右下の簡易ルールボタン -->
<button class="rule-fab-btn" onclick="openRuleModal()" title="簡易ルール">?</button>

<!-- 📜 簡易ルールモーダルウィンドウ -->
<div class="rule-modal-overlay" id="ruleModal" onclick="closeRuleModalOutside(event)">
  <div class="rule-modal-box">
    <h3 class="rule-modal-title">👑 大富豪 簡易ルール 👑</h3>
    <div class="rule-modal-content">
      <p><strong>【基本の目的】</strong><br>持っている手札を一番早くすべてなくして「大富豪」を目指そう！</p>
      
      <p><strong>【カードの強さ（通常時）】</strong><br>3 &lt; 4 &lt; 5 &lt; ... &lt; K &lt; A &lt; 2 &lt; ジョーカー(16)</p>
      
      <p><strong>【主な特殊ルール】</strong></p>
      <ul>
        <li><strong>革命：</strong>同じ数字のカードを4枚以上出すと、カードの強さが逆転します！（2が最弱に、3が最強に）</li>
        <li><strong>8切り：</strong>数字の「8」を含むカードを出すと、その場で場札が流れてもう一度自分の番になります！（4枚同時だと「革命」も一緒に発動！）</li>
		<li><strong>スペ3返し：</strong>場にジョーカーが1枚だけ出ているとき、「スペードの3」を1枚出すことでジョーカーを無効化し、そのまま続けて自分がカードを出せます！</li>
        <li><strong>しばり：</strong>直前の人と「同じスート（マーク）」のカードを続けて出すと、スートが縛られて同じマークしか出せなくなります。</li>
        <li><strong>パス：</strong>出せるカードがない場合や、出さない場合は「パス」を選べます。（場にカードがない時はパスできません）</li>
      </ul>
      
      <p>上位を目指し、華麗に勝利を掴み取りましょう！✨</p>
    </div>
    <button class="rule-close-btn" onclick="closeRuleModal()">閉じる</button>
  </div>
</div>
<!-- 📖 初回アクセス時用：rule.jspを大富豪専用モードで呼び出すモーダル -->
<div class="rule-modal-overlay" id="firstTimeRuleModal" onclick="closeFirstModalOutside(event)">
  <!-- 外側の枠（金色の高級感ある枠） -->
  <div class="rule-modal-box" style="background: rgba(0, 0, 0, 0.95); border: 2px solid #dfac6c; max-width: 900px; width: 92%; height: 85vh; border-radius: 12px; padding: 20px; display: flex; flex-direction: column; box-shadow: 0 0 25px rgba(223, 172, 108, 0.4); box-sizing: border-box;">
    
    <!-- 🌟 インクルード部分（内側の枠や背景を消す） -->
    <div style="flex: 1; overflow-y: auto; overflow-x: hidden; box-sizing: border-box; background: transparent; border: none; padding: 0;">
        <jsp:include page="/WEB-INF/jsp/rule.jsp">
            <jsp:param name="target" value="daifugo" />
        </jsp:include>
    </div>

    <!-- モーダル下部のボタン -->
    <div style="text-align: center; margin-top: 15px; border-top: 1px solid rgba(223, 172, 108, 0.2); padding-top: 15px; background: rgba(0,0,0,0.95);">
      <button onclick="closeFirstRuleModal()" style="background: linear-gradient(135deg, #ffa500, #ff7f50); color: #1a1a1a; border: none; padding: 12px 35px; font-size: 16px; font-weight: bold; border-radius: 10px; cursor: pointer; box-shadow: 0 4px 10px rgba(0,0,0,0.3); transition: transform 0.2s;">
        ゲームを始める！
      </button>
    </div>

  </div>
</div>

<script src="js/confetti.js"></script>
<script>
  // 紙吹雪処理 ＆ 初回フルルールブック自動表示チェック
  const isAlreadyCelebrated = sessionStorage.getItem('celebrated_flag');
  window.addEventListener('DOMContentLoaded', (event) => {
      const shouldCelebrate = <%= rankings != null && rankings.contains(myName) %>;
      if (shouldCelebrate && !isAlreadyCelebrated) {
          confetti({ particleCount: 100, spread: 70, origin: { y: 0.6 } });
          setTimeout(() => { confetti({ particleCount: 80, angle: 60, spread: 55, origin: { x: 0 } }); }, 250);
          setTimeout(() => { confetti({ particleCount: 80, angle: 120, spread: 55, origin: { x: 1 } }); }, 400);
          sessionStorage.setItem('celebrated_flag', 'true');
      }

      // ── 初回アクセス時だけ自動でフルルールブックを表示 ──
      const hasSeenRule = sessionStorage.getItem('has_seen_rule');
      if (!hasSeenRule) {
          const firstModal = document.getElementById("firstTimeRuleModal");
          if (firstModal) {
              firstModal.classList.add("open");
          }
      }
  });

//CPU自動ターン処理
  if (typeof isCpuRunning === 'undefined') {
      var isCpuRunning = false;
  }

  (function() {
      if (isCpuRunning === true) return;

      const isGameExist = "<%= game %>";
      if (isGameExist !== "null" && isGameExist !== "") {
          const currentTurnUser = "<%= game != null ? game.getCurrentTurnUser() : "" %>";
          const rankingsSize = <%= (game != null && game.getRankings() != null) ? game.getRankings().size() : 0 %>;

          const rankingsList = [
              <% if (game != null && game.getRankings() != null) { 
                  for (String r : game.getRankings()) { %> "<%= r %>", <% } 
              } %>
          ];
          const isUserFinished = rankingsList.includes("<%= myName %>");

          if (currentTurnUser !== "<%= myName %>" && currentTurnUser !== "" && rankingsSize < 4 && !isUserFinished) {
              isCpuRunning = true;

              // ========================================================
              // 8切りが起きている時は、演出を見せるために待ち時間を4秒に延ばす
              // ========================================================
              const isEightCut = <%= game != null && game.isEightCut %>;
              const isSpade3Cut = <%= game != null && game.isSpade3Cut %>;
              const waitTime = (isEightCut || isSpade3Cut) ? 4000 : 2000; // 特殊効果なら4秒、通常は2秒

              setTimeout(() => {
                  const form = document.createElement('form');
                  form.method = 'POST';
                  form.action = 'DaifugoServlet'; 
                  
                  const input = document.createElement('input');
                  input.type = 'hidden';
                  input.name = 'action';
                  input.value = 'cpu_run';
                  
                  form.appendChild(input);
                  document.body.appendChild(form);
                  form.submit(); 
              }, waitTime); // ★変数 waitTime に変更
          }
      }
  })();

  function toggleMenu(e) {
      if(e) e.stopPropagation();
	    const menu = document.getElementById("dropdownMenu");
	    const trigger = document.getElementById("menuTrigger");
	    menu.classList.toggle("open");
	    trigger.classList.toggle("active");
	}

	window.addEventListener("click", (e) => {
	    const menu = document.getElementById("dropdownMenu");
	    const trigger = document.getElementById("menuTrigger");
      if(menu && trigger) {
          if (!trigger.contains(e.target) && !menu.contains(e.target)) {
              menu.classList.remove("open");
              trigger.classList.remove("active");
          }
      }
	});

  const cpuMonitorTimer = setInterval(() => {
      const currentTurnUser = "<%= game != null ? game.getCurrentTurnUser() : "" %>";
      const rankingsSize = <%= (game != null && game.getRankings() != null) ? game.getRankings().size() : 0 %>;

      const rankingsList = [
          <% if (game != null && game.getRankings() != null) { 
              for (String r : game.getRankings()) { %> "<%= r %>", <% } 
          } %>
      ];
      const isUserFinished = rankingsList.includes("<%= myName %>");

      if (currentTurnUser !== "<%= myName %>" && currentTurnUser !== "" && rankingsSize < 4 && !isUserFinished) {
          if (!isCpuRunning) {
              isCpuRunning = true;
              clearInterval(cpuMonitorTimer);
              
              const form = document.createElement('form');
              form.method = 'POST';
              form.action = 'DaifugoServlet'; 
              
              const input = document.createElement('input');
              input.type = 'hidden';
              input.name = 'action';
              input.value = 'cpu_run';
              
              form.appendChild(input);
              document.body.appendChild(form);
              form.submit(); 
          }
      }
  }, 2000);

  // 📜 簡易ルール（右下の「？」ボタン）モーダルの開閉用スクリプト
  function openRuleModal() {
      const modal = document.getElementById("ruleModal");
      if (modal) modal.classList.add("open");
  }

  function closeRuleModal() {
      const modal = document.getElementById("ruleModal");
      if (modal) modal.classList.remove("open");
  }

  function closeRuleModalOutside(event) {
      const modal = document.getElementById("ruleModal");
      if (event.target === modal) {
          modal.classList.remove("open");
      }
  }

  // 📖 初回フルルールブックモーダルを閉じる処理
  function closeFirstRuleModal() {
      const firstModal = document.getElementById("firstTimeRuleModal");
      if (firstModal) {
          firstModal.classList.remove("open");
          firstModal.style.display = 'none'; 
          sessionStorage.setItem('has_seen_rule', 'true'); // 「見たよ」と記録
      }
  }

  function closeFirstModalOutside(event) {
      const firstModal = document.getElementById("firstTimeRuleModal");
      if (event.target === firstModal) {
          closeFirstRuleModal();
      }
  }
</script>
<% if (game != null && (game.isEightCut || game.isSpade3Cut)) { %>
    <script>
        (function() {
            const popup = document.querySelector('.epic-popup-overlay');
            const ghostGroup = document.getElementById('ghost-eight-group'); // 8のグループ
            const container = document.getElementById('game-field-container'); // カード置き場

            // 2000ミリ秒（2秒）後に実行
            setTimeout(() => {
                // 1. 2秒後に「8切り」または「スペ3返し」の全画面ポップアップを非表示にする
                if (popup) popup.style.display = 'none'; 
                
                // 2. 8切りの幻影グループがあれば完全に消去
                if (ghostGroup) ghostGroup.remove(); 
                
                // 3. ★【重要】カード置き場（container）の中身（本物のスペ3カードデータ）を2秒後に丸ごと完全消去！
                if (container) {
                    container.innerHTML = ''; // 中身のトランプ要素を完全に破壊して消し去ります
                    
                    // 4. 消えた後の場札エリアに「場は流されました」という文字を出現させる
                    const text = document.createElement('p');
                    text.style.opacity = '0.5';
                    text.style.fontSize = '13px';
                    text.style.lineHeight = '100px';
                    text.style.width = '100%';
                    text.style.margin = '0';
                    text.innerText = '場は流されました';
                    container.appendChild(text);
                }
            }, 2000); // 他の通常カードと全く同じ「2秒」でお片付け
        })();
    </script>
<% } %>
</body>
</html>