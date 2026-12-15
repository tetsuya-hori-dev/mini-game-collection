<%@ page contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    // パラメータを受け取って「UNOモード」かどうかを判定する
    String target = request.getParameter("target");
    boolean isUnoOnly = "uno".equals(target);
%>
<%@ page import="model.UnoSession" %>
<%@ page import="model.User" %>
<%@ page import="model.UnoCard" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Player" %>
<%@ page import="java.util.ArrayList" %>

<% 
    // ログインユーザー
    User loginUser = (User) session.getAttribute("loginUser");
    String user_name ="プレイヤー";
    String userIconPath = "default_icon.png";

    if (loginUser != null) {
    	user_name = loginUser.getUserName();
    	
    	//UserオブジェクトからのDBのicon_idを取得
    	String iconId = loginUser.getIconId();
    	
    	if(iconId != null && !iconId.trim().isEmpty()){
    		userIconPath = iconId.trim();
    		
    		//DBに拡張子が保存されていない場合だけ.pngを追加
    		if(!userIconPath.toLowerCase().endsWith(".png")){
    			userIconPath += ".png";
    		}
    	}
    }
    
    // UNOゲーム
    UnoSession unoSession = (UnoSession) session.getAttribute("currentUnoSession" );

    boolean hasGameStarted = (unoSession != null);
    
 // サーブレットからの指示（showRuleOnStart）をそのまま受け取る
    Boolean showRuleOnStart = (Boolean) session.getAttribute("showRuleOnStart");
    boolean isFirstStart = (showRuleOnStart != null && showRuleOnStart);
    
    // 一度画面の判定に使ったらセッションから消す
    if (showRuleOnStart != null) {
        session.removeAttribute("showRuleOnStart");
    }
    
    // 手札枚数 / UNO待機 / 色選択
    int myHandSize = 0;
    if (unoSession != null && loginUser != null) {
         List<UnoCard> currentMyHand = unoSession.getUserHand(loginUser.getUserName() );
         if (currentMyHand != null) { 
        	 myHandSize = currentMyHand.size();
        }
    }

    boolean isUnoWaiting =(unoSession != null && myHandSize == 1);
    boolean showColorPicker =(unoSession != null && unoSession.isWaitingForColorSelection());

    // 自分のターンかどうかの判定
    boolean isMyTurn = false;
    if (unoSession != null && loginUser != null) {
        String currentTurn = unoSession.getCurrentTurnUser();
        String myName = loginUser.getUserName();
        isMyTurn = (currentTurn != null && currentTurn.equals(myName));
    }
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>UNO ゲーム画面</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/uno.css">
<style>
    <%-- 先ほど設定した isUnoOnly や isDaifugoOnly による非表示CSSをここに書く --%>
    <% if (isUnoOnly) { %>
        .game-menu-grid, #solitaire, #daifugo, #liarsdice, .back-btn-container {
            display: none !important;
        }
        .rule-container {
            background: transparent !important;
            border: none !important;
            box-shadow: none !important;
            padding: 0 !important;
            margin: 0 !important;
            max-width: 100% !important;
        }
    <% } %>
</style>
<style>
   body {
        <% if (unoSession == null) { %>
            background-image: linear-gradient(rgba(0, 0, 0, 0.5), rgba(0, 0, 0, 0.5)), url('<%= request.getContextPath() %>/images/uno_start.jpg');
            background-size: cover;
            background-position: center;
            background-repeat: no-repeat;
        <% } else { %>
            background: radial-gradient(circle at center, #064e3b 0%, #022c22 100%);
        <% } %>
        min-height: 100vh;
        overflow-y: auto;     /* ❗ 高さが足りない時は縦スクロールを出して、下のボタンまで届くようにする */
        margin: 0;
        padding-bottom: 30px; /* 一番下のボタンが画面の底にピタッとくっつかないように余白を空ける */
    }
</style>
</head>
<body>
<%
    String effect = (String) request.getAttribute("actionEffect");
    if (effect != null && !effect.isEmpty()) {
        if (effect.equals("UNO!")) {
            // === パチンコ大当り風・激アツUNO演出 ===
%>
    <div class="pachinko-uno-popup">
        <div class="pachinko-uno-text"><%= effect %></div>
    </div>
<% 
        } else {
            // === 通常のカード効果や色変更の演出 ===
            String textColor = "#ffffff";
            String glowColor = "#ff007f";
            String upperEffect = effect.toUpperCase();
            if (upperEffect.contains("RED")) {
                textColor = "#ff4d4d";
                glowColor = "#ff0000";
            } else if (upperEffect.contains("BLUE")) {
                textColor = "#4dabf7";
                glowColor = "#0066ff";
            } else if (upperEffect.contains("GREEN")) {
                textColor = "#40c057";
                glowColor = "#00b020";
            } else if (upperEffect.contains("YELLOW")) {
                textColor = "#ffd43b";
                glowColor = "#ffaa00";
            }
%>
    <div class="action-popup">
        <div class="action-popup-text" style="color: <%= textColor %>; text-shadow: 0 0 20px rgba(0, 0, 0, 0.8), 0 0 40px <%= glowColor %>, 0 0 60px <%= glowColor %>;">
            <%= effect %>
        </div>
    </div>
<% 
        }
    } 
%>
<!-- ヘッダー -->
<div class="header-container">
    <h1 class="logo-casino">
        UNO GAME
    </h1>
    <div class="header-right">
        <%
            String displayName =(loginUser != null)? loginUser.getUserName(): "ゲスト";
        %>
        <div class="user-status">
            <img src="<%= request.getContextPath() %>/images/<%= userIconPath %>" alt="User Avatar" class="user-avatar">
            <div class="user-name">
                <%= displayName %>
                さんログイン中
            </div>
        </div>
        <!-- メニューボタン -->
        <button class="menu-trigger" id="menuTrigger" onclick="toggleMenu()" type="button" >
            <span></span>
            <span></span>
            <span></span>
        </button>
        <!-- メニュー -->
        <ul class="dropdown-menu" id="dropdownMenu">
            <li class="dropdown-item">
                <a href="<%= request.getContextPath() %>/UnoServlet?action=top" class="dropdown-link">
                    トップに戻る
                </a>
            </li>
            <li class="dropdown-item">
                 <a href="<%= request.getContextPath() %>/UnoServlet?action=rule" target="_blank" class="dropdown-link" style="display:block; text-decoration:none;">
                    ルールブック
                </a>
            </li>
            <li class="dropdown-item">
                <form action="<%= request.getContextPath() %>/LogoutServlet" method="POST" style="margin: 0;" >
                    <button type="submit" class="dropdown-link dropdown-logout-btn">
                        ログアウト
                    </button>
                </form>
            </li>
        </ul>
    </div>
</div>
<div class="container" style="display: flex; justify-content: center; align-items: center; width: 100%; height: 100%;">

<% if (unoSession == null) { %>
    <!-- ゲーム開始画面 -->
    <!-- タイトルをパネルの中に統合 -->
        <div style="margin-top: -60px; width: 100%; max-width: 440px;">
        <div style="background: linear-gradient(135deg, #0f172a, #1e293b); padding: 40px; border-radius: 16px; box-shadow: 0 10px 30px rgba(0,0,0,0.6); border: 1px solid rgba(255,255,255,0.15);">
            <h1 style="
                margin: 0 0 25px 0; 
                font-size: 46px; 
                font-weight: 900;
                letter-spacing: 4px; 
                text-align: center; /* ← ここで真ん中に配置 */
                background: linear-gradient(135deg, #ff66b2 0%, #33ffff 100%);
                -webkit-background-clip: text;
                -webkit-text-fill-color: transparent;
            ">
                UNO GAME
            </h1>
        
        <!-- 人数選択フォーム -->
 <form action="<%= request.getContextPath() %>/UnoServlet" method="get" style="display: flex; flex-direction: column; gap: 20px; width: 100%; margin: 0;">
     <input type="hidden" name="action" value="start">
     
     <div style="display: flex; flex-direction: column; gap: 8px; width: 100%; text-align: left;">
        <label for="playerCount" style="font-size: 14px; font-weight: bold; color: #94a3b8; letter-spacing: 1px;">プレイ人数</label>
        <%
            Integer savedCount = (Integer) session.getAttribute("savedPlayerCount");
            if (savedCount == null) savedCount = 2;
        %>
        <select name="playerCount" id="playerCount" style="width: 100%; padding: 12px 14px; font-size: 16px; border-radius: 10px; background: #1e293b; color: white; border: 1px solid rgba(255,255,255,0.2); cursor: pointer; outline: none; box-sizing: border-box; pointer-events: auto;">
            <option value="2" <%= savedCount == 2 ? "selected" : "" %>>2人プレイ</option>
            <option value="3" <%= savedCount == 3 ? "selected" : "" %>>3人プレイ</option>
            <option value="4" <%= savedCount == 4 ? "selected" : "" %>>4人プレイ</option>
            <option value="5" <%= savedCount == 5 ? "selected" : "" %>>5人プレイ</option>
        </select>
    </div>
                
                <!-- ボタンを横並びにするコンテナ -->
                <div style="display: flex; gap: 12px; width: 100%;">
                    
                    <!-- スタートボタン -->
                    <button type="submit" onclick="localStorage.setItem('unoGameStarted', 'true');" style="
                            flex: 1;
                            background: linear-gradient(135deg, #ff007f 0%, #d946ef 100%);
                            color: white;
                            border: none;
                            padding: 14px 10px;
                            font-size: 16px;
                            font-weight: bold;
                            border-radius: 12px;
                            cursor: pointer;
                            box-shadow: 0 6px 18px rgba(255, 0, 127, 0.4);
                            white-space: nowrap;
                            box-sizing: border-box;
                        ">
                            スタート
                    </button>
                    
                    <!-- トップに戻るボタン（<a>タグに変更してフォームの競合をなくす） -->
                    <a href="<%= request.getContextPath() %>/UnoServlet?action=top" style="
                            flex: 1;
                            display: flex;
                            align-items: center;
                            justify-content: center;
                            text-decoration: none;
                            background: linear-gradient(135deg, #0284c7 0%, #0369a1 100%);
                            color: #f8fafc;
                            border: 1px solid rgba(255, 255, 255, 0.2);
                            padding: 14px 10px;
                            font-size: 16px;
                            font-weight: bold;
                            border-radius: 12px;
                            box-shadow: 0 6px 18px rgba(0, 0, 0, 0.4);
                            white-space: nowrap;
                            box-sizing: border-box;
                         ">
                            トップに戻る
                     </a>
                </div>
            </form>
        </div>
    </div>
<% } else { %>
    <div class="game-container" style="display:flex; flex-direction:column; align-items:center; justify-content:center; width:100%; height:100%; padding-top:60px; box-sizing:border-box;">
        <%
            List<Player> playerList = unoSession.getPlayers();
            Map<String, List<UnoCard>> allHands = unoSession.getHands();
            
            String currentTurn = unoSession.getCurrentTurnUser();
            String myName = (loginUser != null) ? loginUser.getUserName() : "";
            List<UnoCard> myHand = (loginUser != null) ? unoSession.getUserHand(myName) : null;
            int totalPlayers = playerList != null ? playerList.size() : 1;
            
            isMyTurn = (currentTurn != null && currentTurn.equals(myName));
            showColorPicker = unoSession.isWaitingForColorSelection(); 
            
            //自分以外のプレイヤーをリストとして抽出
            List<Player> cpuPlayers = new ArrayList<>();
            if (playerList != null && loginUser != null){
            	myName = loginUser.getUserName();
            	for(Player p : playerList){
            		if(!p.getPlayerId().equals(myName)){
            			cpuPlayers.add(p);
            		}
                }
            }
            
        %>
        <!-- 全配置する3×3テーブル -->
        <table width="95%" border="0" cellpadding="0" cellspacing="0" style="height: 80vh; max-width: 1400px;">            
            <!-- 【1行目：上側】2人または4人・5人の時の上部CPU -->
            <tr>
                <td align="center" colspan="3" valign="top" style="height: 15%;">
                    <% if(totalPlayers == 2 && cpuPlayers.size() >= 1){
                        //2人なら真上に1人
                        Player cpu = cpuPlayers.get(0);
                        boolean isTurn = cpu.getPlayerId().equals(currentTurn);
                        List<UnoCard> h = allHands.get(cpu.getPlayerId());
                        
                     // ここから動的サイズ計算（30枚対応・1行固定）
                        int cpuHandSize = (h != null) ? h.size() : 0;
                        int cpuCardWidth = 24;
                        int cpuCardHeight =35;
                        int cpuGap = 3;
                        if (cpuHandSize > 12) {
                        	int extra = cpuHandSize - 12;
                            cpuCardWidth = (int)Math.max(14, 24 - (extra * 0.8));
                            cpuCardHeight = (int)(cpuCardWidth * 1.43);
                            cpuGap = Math.max(2,3 - (extra / 15));
                        }
                    %>
                    <!-- 2人プレイ時の上部CPU -->
                        <div class="player-card-box" style="border: <%= isTurn ? "3px solid #10b981" : "1px solid rgba(255,255,255,0.25)" %>; box-shadow: <%= isTurn ? "0 0 15px rgba(16,185,129,0.4)" : "0 6px 14px rgba(0,0,0,0.4)" %>; margin-top: -15px;">
                            <p style="margin:0 0 6px 0; font-weight:bold; font-size:20px; color: <%= isTurn ? "#34d399" : "white" %>;">
                                <%= cpu.getName() %> <%= isTurn ? " (ターン)" : "" %>
                            </p>
                            <p style="margin:0 0 8px 0; font-size:15px;">手札: <strong><%= h != null ? h.size() : 0 %>枚</strong></p>
                            <% if (h != null && h.size() == 0) { %>
                                <div style="margin: 6px 0;">
                                    <span class="cpu-clear-badge">あがり！ 🎉</span>
                                </div>
                            <% } else { %>
                            <div style="display:flex; gap:<%= cpuGap %>px; justify-content:center; flex-wrap:nowrap;">
                                <% if (h != null) { for (int i = 0; i < h.size(); i++) { %>
                                   <img src="<%= request.getContextPath() %>/UNOimages/backuno.png" alt="裏面" style="width:<%= cpuCardWidth %>px; height:<%= cpuCardHeight %>px; object-fit:contain; border-radius:3px; box-shadow: 0 3px 6px rgba(0,0,0,0.4);">
                                <% }} %>
                            </div>
                            <% } %>
                        </div>
                    
                    <%  }else if(totalPlayers == 4 && cpuPlayers.size() >= 3){
                    	//4人の場合はインデックス１（2番目のCPU）が上
                    	Player cpu = cpuPlayers.get(1);
                    	boolean isTurn = cpu.getPlayerId().equals(currentTurn);
                    	List<UnoCard> h = allHands.get(cpu.getPlayerId());
                    	
                    	// 動的サイズ計算を適用
                    	int cpuHandSize = (h != null) ? h.size() : 0;
                    	int cpuCardWidth = 24;
                    	int cpuCardHeight = 35;
                    	int cpuGap = 3;
                    	if (cpuHandSize > 12) {
                    		int extra = cpuHandSize -12;
                    	    cpuCardWidth = (int)Math.max(14, 24 - (extra * 0.8));
                    	    cpuCardHeight = (int)(cpuCardWidth * 1.43);
                    	    cpuGap = Math.max(2,3 - (extra/15));
                    	}
                     %>
                       <!-- 4人プレイ時の上部CPU -->
                        <div class="player-card-box" style="border: <%= isTurn ? "3px solid #10b981" : "1px solid rgba(255,255,255,0.25)" %>; box-shadow: <%= isTurn ? "0 0 15px rgba(16,185,129,0.4)" : "0 6px 14px rgba(0,0,0,0.4)" %>; margin-top: -15px;">
                            <p style="margin:0 0 6px 0; font-weight:bold; font-size:20px; color: <%= isTurn ? "#34d399" : "white" %>;">
                                <%= cpu.getName() %> <%= isTurn ? " (ターン)" : "" %>
                            </p>
                            <p style="margin:0 0 8px 0; font-size:15px;">手札: <strong><%= h != null ? h.size() : 0 %>枚</strong></p>
                            <% if (h != null && h.size() == 0) { %>
                                <div style="margin: 6px 0;">
                                    <span class="cpu-clear-badge">あがり！ 🎉</span>
                                </div>
                            <% } else { %>
                            <div style="display:flex; gap:<%= cpuGap %>px; justify-content:center; flex-wrap:nowrap;">
                                <% if (h != null) { for (int i = 0; i < h.size(); i++) { %>
                                    <img src="<%= request.getContextPath() %>/UNOimages/backuno.png" alt="裏面" style="width:<%= cpuCardWidth %>px; height:<%= cpuCardHeight %>px; object-fit:contain; border-radius:3px; box-shadow: 0 3px 6px rgba(0,0,0,0.4);">
                                <% }} %>
                            </div>
                           <% } %>
                        </div>
                       
                       <!--  上部中央のCPU表示 -->
                    <% }else if((totalPlayers == 3 && cpuPlayers.size() >= 2)|| (totalPlayers == 5 && cpuPlayers.size() >= 4)){
                       //3人または5人の場合は上部に2人並べる
                       Player cpu1,cpu2;
                       if (totalPlayers == 3){
                    	   cpu1 = cpuPlayers.get(0);
                    	   cpu2 = cpuPlayers.get(1);
                       }else{
                    	   cpu1 = cpuPlayers.get(1);
                    	   cpu2 = cpuPlayers.get(2);
                       }
                       boolean isTurn1 = cpu1.getPlayerId().equals(currentTurn);
                       boolean isTurn2 = cpu2.getPlayerId().equals(currentTurn);
                       List<UnoCard> h1 = allHands.get(cpu1.getPlayerId());
                       List<UnoCard> h2 = allHands.get(cpu2.getPlayerId());
                       
                       //CPU1用の動的サイズ計算
                       int h1Size = (h1 != null) ? h1.size() : 0;
                       int h1CardWidth = 24;
                       int h1CardHeight = 35;
                       int h1Gap = 3;
                       if (h1Size > 12) {
                    	   int extra1 = h1Size - 12;
                           h1CardWidth = (int)Math.max(14, 24 - (extra1 * 0.8));
                           h1CardHeight = (int)(h1CardWidth * 1.43);
                           h1Gap = Math.max(2,3 - (extra1 / 15));
                       }
                       
                       // cpu2用の動的サイズ計算
                       int h2Size = (h2 != null) ? h2.size() : 0;
                       int h2CardWidth = 24;
                       int h2CardHeight = 35;
                       int h2Gap = 3;
                       if (h2Size > 12) {
                    	   int extra2 = h2Size - 12;
                           h2CardWidth = (int)Math.max(14, 24 - (extra2 * 0.8));
                           h2CardHeight = (int)(h2CardWidth * 1.43);
                           h2Gap = Math.max(2,3 - (extra2 / 15));
                       }
                       
                    %> 
                       <div style="display: flex; justify-content: center; gap: 40px; margin-top: -15px;">
                          <!-- 上・左寄りのCPU (cpuPlayers.get(1)) -->
                          <div class="player-card-box" style="border: <%= isTurn1 ? "3px solid #10b981" : "1px solid rgba(255,255,255,0.25)" %>; box-shadow: <%= isTurn1 ? "0 0 15px rgba(16,185,129,0.4)" : "0 6px 14px rgba(0,0,0,0.4)" %>;">
                              <p style="margin:0 0 6px 0; font-weight:bold; font-size:18px; color: <%= isTurn1 ? "#34d399" : "white" %>;"><%= cpu1.getName() %> <%= isTurn1 ? " (ターン)" : "" %></p>
                              <p style="margin:0 0 8px 0; font-size:14px;">手札: <strong><%= h1 != null ? h1.size() : 0 %>枚</strong></p>
                              <% if (h1 != null && h1.size() == 0) { %>
                                <div style="margin: 6px 0;">
                                    <span class="cpu-clear-badge">あがり！ 🎉</span>
                                </div>
                             <% } else { %>
                              <div style="display:flex; gap:<%= h1Gap %>px; justify-content:center;">
                                  <% if (h1 != null) { for (int i = 0; i < h1.size(); i++) { %>
                                      <img src="<%= request.getContextPath() %>/UNOimages/backuno.png" style="width:<%= h1CardWidth %>px; height:<%= h1CardHeight %>px; object-fit:contain; border-radius:2px;">
                                  <% }} %>
                              </div>
                             <% } %>
                          </div>
                          
                          <!-- 上・右寄りのCPU (cpuPlayers.get(2)) -->
                          <div class="player-card-box" style="border: <%= isTurn2 ? "3px solid #10b981" : "1px solid rgba(255,255,255,0.25)" %>; box-shadow: <%= isTurn2 ? "0 0 15px rgba(16,185,129,0.4)" : "0 6px 14px rgba(0,0,0,0.4)" %>;">
                              <p style="margin:0 0 6px 0; font-weight:bold; font-size:18px; color: <%= isTurn2 ? "#34d399" : "white" %>;"><%= cpu2.getName() %> <%= isTurn2 ? " (ターン)" : "" %></p>
                              <p style="margin:0 0 8px 0; font-size:14px;">手札: <strong><%= h2 != null ? h2.size() : 0 %>枚</strong></p>
                              <% if (h2 != null && h2.size() == 0) { %>
                                <div style="margin: 6px 0;">
                                    <span class="cpu-clear-badge">あがり！ 🎉</span>
                                </div>
                              <% } else { %>
                              <div style="display:flex; gap:<%= h2Gap %>px; justify-content:center;">
                                  <% if (h2 != null) { for (int i = 0; i < h2.size(); i++) { %>
                                      <img src="<%= request.getContextPath() %>/UNOimages/backuno.png" style="width:<%= h2CardWidth %>px; height:<%= h2CardHeight %>px; object-fit:contain; border-radius:2px;">
                                  <% }} %>
                              </div>
                            <% } %>
                          </div>
                       </div>
                   <% } %>
               </td>
            </tr>
            
            <!-- 【2行目：中側】左側、中央エリア、右側 -->
            <tr>
                <!-- 左側：常に最初のCPU（インデックス0 = 自分の次の人） -->
                <td align="left" valign="middle" width="33%" style="height: 38%;">
                    <% 
                       Player leftCpu = null;
                       if (cpuPlayers != null && !cpuPlayers.isEmpty() && totalPlayers >= 4){
                           leftCpu = cpuPlayers.get(0);
                       }
                       if(leftCpu != null){
                           boolean isTurn = leftCpu.getPlayerId().equals(currentTurn);
                           List<UnoCard> h = allHands.get(leftCpu.getPlayerId());
                           
                           int leftHandSize = (h != null) ? h.size() : 0;
                           int leftCardWidth = 24;
                           int leftCardHeight = 35;
                           int leftGap = 3;
                           if (leftHandSize > 10) {
                               leftCardWidth = Math.max(13, 24 - (leftHandSize - 10) * 10 / 20);
                               leftCardHeight = 33;
                               leftGap = 2;
                           }
                    %>
                        <div class="player-card-box" style="border: <%= isTurn ? "3px solid #10b981" : "1px solid rgba(255,255,255,0.25)" %>; margin-left: 10px; box-shadow: <%= isTurn ? "0 0 15px rgba(16,185,129,0.4)" : "0 6px 14px rgba(0,0,0,0.4)" %>;">
                            <p style="margin:0 0 4px 0; font-weight:bold; font-size:20px; color: <%= isTurn ? "#34d399" : "white" %>;"><%= leftCpu.getName() %> <%= isTurn ? " (ターン)" : "" %></p>
                            <p style="margin:0 0 6px 0; font-size:15px;">手札: <strong><%= h != null ? h.size() : 0 %>枚</strong></p>
                            <% if (h != null && h.size() == 0) { %>
                                <div style="margin: 6px 0;">
                                    <span class="cpu-clear-badge">あがり！ 🎉</span>
                                </div>
                            <% } else { %>
                            <div style="display:flex; gap:<%= leftGap %>px; justify-content:center; flex-wrap:nowrap;">
                                <% if (h != null) { for (int i = 0; i < h.size(); i++) { %>
                                    <img src="<%= request.getContextPath() %>/UNOimages/backuno.png" style="width:<%= leftCardWidth %>px; height:<%= leftCardHeight %>px; object-fit:contain; border-radius:2px;">
                                <% }} %>
                            </div>
                          <% } %>
                        </div>
                    <% } %>
                </td>
                        
                <!-- 中央：場・山札・捨て札・状態表示 -->
                <td align="center" valign="middle" width="34%" style="height: 100%;">
          
                        <!-- ターンの案内と色表示 -->
                        <div style="text-align:center; color:white; margin-bottom:15px; font-weight:bold;">
                            <p style="font-size:22px; margin:0 0 5px 0; min-height:26px;">
                                <% if (currentTurn != null && !currentTurn.isEmpty()) { 
                                   // 現在の手番プレイヤーオブジェクトから名前（getName）を安全に取得する
                                    model.Player currentP = (unoSession != null) ? unoSession.getCurrentPlayer() : null;
                                    String currentName = (currentP != null) ? currentP.getName() : currentTurn;
                                %>
                                    <span style="color:#38bdf8; text-shadow: 0 2px 4px rgba(0,0,0,0.4);">【 <%= currentName %> さんのターンです 】</span>
                                <% } %>
                            </p>
                            <%
                             //セッションから現在の色の文字列表現を取得する
                              Object colorObj = unoSession.getCurrentColor();
                               String colorStr = (colorObj != null) ? colorObj.toString() : "なし";
                        
                             //色に応じたカラーコードを決定する
                              String colorCode = "#ffffff";
                              if (colorStr.equals("Red")) {
                                  colorCode = "#ef4444"; // 赤
                              } else if (colorStr.equals("Blue")) {
                                  colorCode = "#3b82f6"; // 青
                              } else if (colorStr.equals("Green")) {
                                  colorCode = "#10b981"; // 緑
                              } else if (colorStr.equals("Yellow")) {
                                  colorCode = "#facc15"; // 黄
                              }
                             %>
                            <p style="font-size:18px; margin:0; text-align:center;">
                              現在の色:
                              <span style="color:<%= colorCode %>; font-size:22px; font-weight:bold;text-shadow: 0 0 10px <%= colorCode %>55,0 2px 4px rgba(0,0,0,0.6);">
                                  <%= colorStr %>
                              </span>
                            </p>
                        </div>

                        <!-- 山札・ぐるぐるインジケーター・場札の並び -->
                        <div style="display:flex; gap:25px; align-items:center; justify-content:center; width:100%;">
                            <!-- 山札 -->
                            <form action="<%= request.getContextPath() %>/UnoServlet" method="post" style="margin:0;">
                                <input type="hidden" name="action" value="draw">
                                <button type="submit" class="game-button" style="background:none; padding:0; border-radius:12px;" <%= !isMyTurn || unoSession.isWaitingForColorSelection() ? "disabled" : "" %>>
                                    <div style="width:105px; height:150px; background:#1e293b; border:3px solid white; border-radius:12px; display:flex; align-items:center; justify-content:center; color:white; font-weight:bold; font-size:16px; box-shadow: 0 6px 16px rgba(0,0,0,0.6);">
                                        山札
                                    </div>
                                </button>
                            </form>

                            <!-- ★ 真ん中のぐるぐるインジケーター -->
                            <div class="center-direction-indicator" title="<%= unoSession.isClockwise() ? "順方向 (時計回り)" : "逆方向 (反時計回り)" %>">
                                <div class="center-rotation-ring <%= unoSession.isClockwise() ? "clockwise" : "counter-clockwise" %>"></div>
                                <div class="center-direction-icon">
                                    <%= unoSession.isClockwise() ? "↻" : "↺" %>
                                </div>
                            </div>

                            <!-- 場札 -->
                            <div>
                                <% if (unoSession.getTopCard() != null) { %>
                                    <img src="<%= request.getContextPath() %>/<%= unoSession.getTopCard().getImagePath() %>" alt="場札" style="width:105px; height:150px; border-radius:12px; box-shadow: 0 6px 16px rgba(0,0,0,0.6); object-fit:cover;">
                                <% } else { %>
                                    <div style="width:105px; height:150px; border:3px dashed white; border-radius:12px; display:flex; align-items:center; justify-content:center; color:white; font-size:16px;">
                                        なし
                                    </div>
                                <% } %>
                            </div>
                        </div>
                </td>
                <!-- 右側：人数に応じた最後のCPU -->
                <td align="right" valign="middle" width="33%">
                    <% 
                       Player rightCpu = null;
                       if (totalPlayers == 4 && cpuPlayers.size() >=3){
                    	   rightCpu = cpuPlayers.get(2); //4人の時は3人目が右
                       }else if(totalPlayers == 5 && cpuPlayers.size() >=4){
                    	   rightCpu = cpuPlayers.get(3); //5人の時は4人目が右
                       }
                       
                       if(rightCpu != null){
                    	   boolean isTurn = rightCpu.getPlayerId().equals(currentTurn);
                           List<UnoCard> h = allHands.get(rightCpu.getPlayerId());
                           
                        // 右側CPU用：動的サイズ計算（30枚対応・1行固定）
                           int rightHandSize = (h != null) ? h.size() : 0;
                           int rightCardWidth = 24;
                           int rightCardHeight = 35;
                           int rightGap = 3;
                           if (rightHandSize > 10) {
                               rightCardWidth = Math.max(13, 24 - (rightHandSize - 10) * 10 / 20);
                               rightCardHeight = 33;
                               rightGap = 2;
                           }
                    %>
                        <div class="player-card-box" style="border: <%= isTurn ? "3px solid #10b981" : "1px solid rgba(255,255,255,0.25)" %>; margin-right: 10px; box-shadow: <%= isTurn ? "0 0 15px rgba(16,185,129,0.4)" : "0 6px 14px rgba(0,0,0,0.4)" %>;">
                            <p style="margin:0 0 4px 0; font-weight:bold; font-size:20px; color: <%= isTurn ? "#34d399" : "white" %>;"><%= rightCpu.getName() %> <%= isTurn ? " (ターン)" : "" %></p>
                            <p style="margin:0 0 6px 0; font-size:15px;">手札: <strong><%= h != null ? h.size() : 0 %>枚</strong></p>
                            <% if (h != null && h.size() == 0) { %>
                                <div style="margin: 6px 0;">
                                    <span class="cpu-clear-badge">あがり！ 🎉</span>
                                </div>
                            <% } else { %>
                            <div style="display:flex; gap:3px; justify-content:center;">
                                <% if (h != null) { for (int i = 0; i < h.size(); i++) { %>
                                    <img src="<%= request.getContextPath() %>/UNOimages/backuno.png" style="width:<%= rightCardWidth %>px; height:<%= rightCardHeight %>px; object-fit:contain; border-radius:2px;">
                                <% }} %>
                            </div>
                          <% } %>
                       </div>
                  <% } %>
                </td>
            </tr>

            <!-- 【3行目：下側】プレイヤーの手札や操作ボタン -->
            <tr>
                <td align="center" colspan="3" valign="bottom" style="height: 46%;">
                    <h2 style="font-size:22px; margin:0 0 5px 0; transform: translateY(-5px); color: <%= isMyTurn ? "#34d399" : "white" %>; text-shadow: <%= isMyTurn ? "0 0 10px rgba(52,211,153,0.6)" : "0 2px 4px rgba(0,0,0,0.3)" %>; transition: all 0.3s;">
                        <%= loginUser != null ? loginUser.getUserName() : "あなた" %> さんの手札
                    </h2>
                    <!-- プレイヤー手札 -->
                    <div style="display:flex; gap:10px; flex-wrap:wrap; justify-content:center; max-width:950px; margin-bottom:10px;">
                    <%
                        if (myHand != null) {
                        	int handSize = myHand.size();
                        	//デフォルトサイズ（30枚まではこのサイズ）
                        	int cardWidth = 80;
                        	int cardHeight = 115;
                        	int gap = 10;
                        	
                        	//31枚以上になったときだけ、枚数に応じて自動で小さくする
                        	if (handSize > 30){
                        		//31枚になった瞬間から、縮小をスタート
                        		int extraCards = handSize - 30;
                        		cardWidth = Math.max(50,75 -(extraCards * 3));
                        		cardHeight = (int)(cardWidth * 1.43);
                        		gap = Math.max(4,10-(extraCards/2));
                        	}
                        	
                            for (int i = 0; i < myHand.size(); i++) {
                                UnoCard card = myHand.get(i);
                    %>
                        <form action="<%= request.getContextPath() %>/UnoServlet" method="post" style="margin:0; position:relative;">
                            <input type="hidden" name="action" value="play">
                            <input type="hidden" name="choiceCard" value="<%= i %>">
                            <button type="submit" style="background:none; border:none; cursor:pointer; padding:0; transition: transform 0.15s;" <%= !isMyTurn || unoSession.isWaitingForColorSelection() ? "disabled" : "" %>>
                                <img src="<%= request.getContextPath() %>/<%= card.getImagePath() %>" alt="手札カード" 
                                  style="width:<%= cardWidth %>px; height:<%= cardHeight %>px; border-radius:8px; object-fit:cover;
                                         transition: all 0.2s ease;
                                         box-shadow: <%= isMyTurn && !unoSession.isWaitingForColorSelection() ? "0 0 18px rgba(52, 211, 153, 0.9), 0 0 6px rgba(52, 211, 153, 0.6)" : "0 4px 12px rgba(0,0,0,0.5)" %>;
                                         transform: <%= isMyTurn && !unoSession.isWaitingForColorSelection() ? "translateY(-6px)" : "translateY(0)" %>;"
                                  onmouseover="this.style.transform='translateY(<%= isMyTurn && !unoSession.isWaitingForColorSelection() ? "-12px" : "-8px" %>)';" 
                                  onmouseout="this.style.transform='translateY(<%= isMyTurn && !unoSession.isWaitingForColorSelection() ? "-6px" : "0" %>)';">
                            </button>
                        </form>
                    <%
                            }
                        }
                    %>
                    </div>

                    <!-- 操作ボタン -->
                    <div style="display:flex; gap:15px; justify-content:center; align-items:center; flex-wrap:wrap; margin-bottom:8px;">
                        <form action="<%= request.getContextPath() %>/UnoServlet" method="post" style="margin:0;">
                            <input type="hidden" name="action" value="draw">
                            <button type="submit" class="game-button" style="background:#00b4d8; padding:10px 22px; font-size:15px;" <%= !isMyTurn || unoSession.isWaitingForColorSelection() ? "disabled" : "" %>>
                                カードを引く
                            </button>
                        </form>
                        <form action="<%= request.getContextPath() %>/UnoServlet" method="post" style="margin:0;">
                            <input type="hidden" name="action" value="pass">
                            <button type="submit" class="game-button" style="background:#70e000; color:#111; padding:10px 22px; font-size:15px;" <%= !isMyTurn || unoSession.isWaitingForColorSelection() || !unoSession.hasDrawnThisTurn() ? "disabled" : "" %>>
                                パス
                            </button>
                        </form>
                        <form action="<%= request.getContextPath() %>/UnoServlet" method="post" style="margin:0;">
                            <input type="hidden" name="action" value="unoCall">
                            <button type="submit" class="game-button" style="background:#ffcc00; color:#111; padding:10px 22px; font-size:15px;">
                                UNO！宣言
                            </button>
                        </form>
                        <form action="<%= request.getContextPath() %>/UnoServlet" method="get" style="margin:0;">
                            <input type="hidden" name="action" value="top">
                            <button type="submit" class="game-button" style="background:#ef4444; padding:10px 22px; font-size:15px;">
                                TOPに戻る
                            </button>
                        </form>
                    </div>
                </td>
            </tr>
        </table>
    </div>
<% } %>
</div>

<!-- サーブレットからの isGameOver が true の場合に 'show' クラスを追加 -->
<div class="popup-overlay ${isGameOver ? 'show' : ''}" id="rankingModal">
    <div class="popup-content party-box" style="background: linear-gradient(135deg, #1e1b4b 0%, #0f172a 100%); border: 2px solid rgba(236, 72, 153, 0.5); box-shadow: 0 0 30px rgba(236, 72, 153, 0.3), inset 0 0 15px rgba(168, 85, 247, 0.2);">
        <div class="party-header" style="color: #f472b6; text-shadow: 0 0 10px rgba(244,114,182,0.6); letter-spacing: 2px;">✨ GAME SET ✨</div>
        <h2 style="color: #ffffff; text-shadow: 0 2px 8px rgba(0,0,0,0.8); border-bottom: 2px solid rgba(236, 72, 153, 0.4); padding-bottom: 12px; margin-bottom: 20px;">ランキング</h2>
        
        <ul style="list-style: none; padding: 0; margin: 0 0 25px 0; text-align: left;">
            <%
                List<String> ranking = (List<String>) request.getAttribute("rankingList");
                if (ranking != null) {
                    for (int i = 0; i < ranking.size(); i++) {
                        int rankNum = i + 1;
                        String rankText = "";
                        String nameColor = "#ffffff";
                        String rankColor = "#e2e8f0";
                        String textShadow = "none";
                        
                        if (rankNum == 1) {
                            rankText = "👑 1位";
                            rankColor = "#facc15";
                            nameColor = "#fef08a";
                            textShadow = "0 0 10px rgba(250,204,21,0.6)";
                        } else if (rankNum == 2) {
                            rankText = "🥈 2位";
                            rankColor = "#94a3b8";
                        } else if (rankNum == 3) {
                            rankText = "🥉 3位";
                            rankColor = "#fb923c";
                        } else if (rankNum == 4) {
                            rankText = "🏅 4位";
                            rankColor = "#38bdf8";
                        } else{
                        	rankText = "🎖️ 5位";
                            rankColor = "#cbd5e1";
                        }
                        	
            %>
                <li style="margin: 12px 0; padding: 6px 4px; font-size: 19px; font-weight: bold; display: flex; align-items: center; text-shadow: <%= textShadow %>;">
                    <span style="display: inline-block; width: 95px; color: <%= rankColor %>;"><%= rankText %></span>
                    <span style="margin-right: 10px; color: #a855f7;">：</span>
                    <span style="color: <%= nameColor %>;"><%= ranking.get(i) %></span>
                </li>
            <% 
                    }
                }
            %>
        </ul>
        
        <!-- 華やかな操作ボタンエリア -->
        <div style="display: flex; gap: 15px; justify-content: center;">
            <!-- もう一度PLAYボタン（華やかなピンク・マゼンタ系） -->
            <form action="<%= request.getContextPath() %>/UnoServlet" method="get" style="margin: 0; flex: 1;">
                <input type="hidden" name="action" value="restart">
                <button type="submit" class="game-button party-btn" style="background: linear-gradient(135deg, #ec4899 0%, #db2777 100%); color: #fff; width: 100%; box-shadow: 0 4px 15px rgba(236, 72, 153, 0.4);">もう一度PLAY</button>
            </form>
            
            <!-- トップへ戻るボタン（ディープパープル系） -->
            <form action="<%= request.getContextPath() %>/UnoServlet" method="get" style="margin: 0; flex: 1;">
                <input type="hidden" name="action" value="top">
                <button type="submit" class="game-button party-btn" style="background: linear-gradient(135deg, #6b21a8 0%, #581c87 100%); color: #e9d5ff; width: 100%; border: 1px solid rgba(236, 72, 153, 0.3);">トップへ戻る</button>
            </form>
        </div>
    </div>
</div>

<script>
    function toggleMenu() {
        const menu = document.getElementById('dropdownMenu');
        const trigger = document.getElementById('menuTrigger');

        menu.classList.toggle('open');
        trigger.classList.toggle('active');
    }

    window.onclick = function(event) {
        if (!event.target.matches('.menu-trigger') &&
            !event.target.closest('.menu-trigger')) {

            const dropdown = document.getElementById('dropdownMenu');
            const trigger = document.getElementById('menuTrigger');

            if (dropdown && dropdown.classList.contains('open')) {
                dropdown.classList.remove('open');

                if (trigger) {
                    trigger.classList.remove('active');
                }
            }
        }
    };

    // --- CPUターン自動進行用変数 ---
    let cpuTimer = null;

    // --- ① 画面上の「？」ボタン等でルールを開く ---
    function openRuleModal() {
        const modal = document.getElementById('ruleModal');
        if (modal) {
            modal.style.display = 'flex';
            modal.style.setProperty('display', 'flex', 'important');
        }

        // CPUタイマーを一時停止
        if (cpuTimer) {
            clearTimeout(cpuTimer);
            cpuTimer = null;
        }
    }

    // --- ② ルールを閉じる ---
    function closeRuleModal() {
        const modal = document.getElementById('ruleModal');
        if (modal) {
            modal.style.display = 'none';
            modal.style.setProperty('display', 'none', 'important');
        }

        // ルールを閉じたら、CPUターンならタイマー再開
        <% if (unoSession != null && !unoSession.isGameOver()) { %>
            const isMyTurnCheck = <%= isMyTurn %>;
            const isColorSelecting = <%= showColorPicker %>;

            if (!isMyTurnCheck && !isColorSelecting) {
                startCpuTimer();
            }
        <% } %>
    }

    // --- ③ CPUを2秒後に進めるタイマー関数 ---
    function startCpuTimer() {
        if (cpuTimer) {
            clearTimeout(cpuTimer);
        }

        cpuTimer = setTimeout(function() {
            const modal = document.getElementById('ruleModal');
            const firstModal = document.getElementById('firstTimeRuleModal');

            const isRuleOpen = (modal && modal.style.display === 'flex') || 
                               (firstModal && firstModal.style.display === 'flex');

            if (!isRuleOpen) {
                location.href = '<%= request.getContextPath() %>/UnoServlet?action=cpuStep';
            }
        }, 2000);
    }

    // --- ④ すべてのルールモーダルを強制非表示にする関数 ---
    function forceHideAllRules() {
        var firstModal = document.getElementById('firstTimeRuleModal');
        if (firstModal) {
            firstModal.style.display = 'none';
            firstModal.style.setProperty('display', 'none', 'important');
        }

        var oldModal = document.getElementById('ruleModal');
        if (oldModal) {
            oldModal.style.display = 'none';
            oldModal.style.setProperty('display', 'none', 'important');
        }
    }

    // --- ⑤ メニュー画面を表示する関数 ---
    function showGameMenuAndBackground() {
        const hiddenElements = document.querySelectorAll('.game-menu-grid, .back-btn-container');
        hiddenElements.forEach(el => {
            el.style.display = ''; 
        });

        document.body.style.backgroundImage = "url('images/uno_start.jpg')";
        document.body.style.backgroundSize = "cover";
        document.body.style.backgroundPosition = "center";
        document.body.style.backgroundColor = ""; 
    }

    // --- ⑥ 「ゲームを始める！」が押されたときの関数 ---
    function closeFirstRuleModal() {
        forceHideAllRules();
        localStorage.setItem('unoGameStarted', 'true');

        const hiddenElements = document.querySelectorAll('.game-menu-grid, .back-btn-container');
        hiddenElements.forEach(el => {
            el.style.display = ''; 
        });

        showGameMenuAndBackground();

        // モーダルを閉じたら、CPUターンならタイマーをスタート！
        <% if (unoSession != null && !unoSession.isGameOver()) { %>
            const isMyTurnCheck = <%= isMyTurn %>;
            const isColorSelecting = <%= showColorPicker %>;
            if (!isMyTurnCheck && !isColorSelecting) {
                startCpuTimer();
            }
        <% } %>
    }

    // --- ⑦ ページ読み込み時の共通処理 ---
    window.addEventListener('DOMContentLoaded', function() {
        var oldRuleModal = document.getElementById('ruleModal');
        if (oldRuleModal) oldRuleModal.style.display = 'none';

        const gameStarted = <%= hasGameStarted ? "true" : "false" %>;
        var hasPlayedBefore = localStorage.getItem('unoGameStarted') === 'true';
        var isFirstStart = <%= isFirstStart %> ;

        if (!gameStarted) {
            showGameMenuAndBackground(); 
            var modal = document.getElementById('firstTimeRuleModal');
            var ruleText = document.getElementById('ruleTextSection');
            if (modal){
                if(isFirstStart){
                    modal.style.display = 'flex';
                    if(ruleText)ruleText.style.display = 'block';
                 }else{
                 modal.style.display = 'none';
                 if(ruleText)ruleText.style.display = 'none';
                 } 
            }
        }else {
            const hiddenElements = document.querySelectorAll('.game-menu-grid, .back-btn-container');
            hiddenElements.forEach(el => {
                el.style.display = ''; 
            });

            document.body.style.backgroundImage = "none";
            document.body.style.backgroundColor = "#064e3b";
        }

        // CPUタイマー起動判定
        <% if (unoSession != null && !unoSession.isGameOver()) { %>
            const isMyTurnCheck = <%= isMyTurn %>;
            const isColorSelecting = <%= showColorPicker %>;
            if (isFirstStart) {
                // 初回はルールを表示するだけ
            } else if (!isMyTurnCheck && !isColorSelecting) {
                startCpuTimer();
            }
        <% } %>

        // 🌟 「ゲームを始める！」ボタンのクリックを確実に紐付ける
        var startBtn = document.getElementById('startGameBtn');
        if (startBtn) {
            startBtn.addEventListener('click', function(event) {
                event.preventDefault();
                event.stopPropagation();
                localStorage.setItem('unoGameStarted','true');
                closeFirstRuleModal();
            });
        }   
    });

    // --- ⑧ モーダルの外側をクリックしたときの処理 ---
    window.addEventListener('click', function(event) {
        var firstModal = document.getElementById('firstTimeRuleModal');
        if (event.target === firstModal) {
            closeFirstRuleModal();
        }

        var oldModal = document.getElementById('ruleModal');
        if (event.target === oldModal) {
            closeRuleModal();
        }
    });
</script>

<!-- 📖 初回自動オープン用モーダル（「ゲームを始める！」ボタン付き） -->
<div class="rule-modal-overlay" id="firstTimeRuleModal" style="display: <%= hasGameStarted ? "none !important;" : "none;" %> position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; z-index: 999999 !important; background: rgba(0,0,0,0.85); align-items: center; justify-content: center;">
  <div class="rule-modal-box" style="background-image: url('images/casinoCard.png'); background-size: cover; background-position: center; border: 2px solid #dfac6c; max-width: 900px; width: 92%; height: 85vh; border-radius: 12px; padding: 20px; display: flex; flex-direction: column; box-shadow: 0 0 25px rgba(223, 172, 108, 0.4); box-sizing: border-box; position: relative; z-index: 1000000;"> 
   
    <div style="flex: 1; overflow-y: auto; overflow-x: hidden; box-sizing: border-box; background: transparent; border: none; padding: 0;">
        <jsp:include page="/WEB-INF/jsp/rule.jsp">
            <jsp:param name="target" value="uno" />
        </jsp:include>
    </div>

    <div style="text-align: center; margin-top: 15px; border-top: 1px solid rgba(223, 172, 108, 0.2); padding-top: 15px; background: rgba(0,0,0,0.85); border-radius: 0 0 10px 10px; position: relative; z-index: 1000004;">
      <button type="button" id="startGameBtn" style="background: linear-gradient(135deg, #ffa500, #ff7f50); color: #1a1a1a; border: none; padding: 12px 35px; font-size: 16px; font-weight: bold; border-radius: 10px; cursor: pointer; box-shadow: 0 4px 10px rgba(0,0,0,0.3); position: relative; z-index: 1000005; pointer-events: auto;">
          ゲームを始める！
      </button>
   </div>
  </div>
</div>

<!-- 📖 ② 「？」ボタン用：古い（シンプルな）ルール説明モーダル -->
<div class="rule-modal" id="ruleModal" style="display: none; position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; z-index: 999999; background: rgba(0,0,0,0.85); align-items: center; justify-content: center; box-sizing: border-box;">
    <div class="rule-modal-content" style="max-width: 750px; width: 95%;">
        <button type="button" class="rule-close-btn" onclick="closeRuleModal()">&times;</button>
        <h2 style="color: #FBF5B7; margin-top: 0; text-align: center; font-size: 26px; border-bottom: 1px solid rgba(255,255,255,0.2); padding-bottom: 12px;">UNO ルール説明</h2>
        <div style="font-size: 15px; line-height: 1.6; padding: 5px 0;">
            <p style="margin: 0 0 8px 0; color: #FFE600;"><strong>【基本ルール】</strong></p>
            <p style="margin: 0 0 12px 0;">場に出ているカードと同じ「色」または「数字・記号」のカードを出していき、最初に手札がなくなった人の勝ちです。以下の特殊カードを出すこともできます。出せるカードがない場合は「1枚引く」ボタンを押し、それでもない場合は「パス」を選びます。手札が残り1枚になったら「UNO宣言」を押し、忘れるとペナルティとして2枚配られます。</p>
            
            <p style="margin: 0 0 6px 0; color: #FFE600;"><strong>【特殊カード】</strong></p>
            <p style="margin: 0 0 4px 0; color: #FBF5B7; font-size: 14px;"><strong>★場札と同じ色、または同じ種類のカードで出せるもの</strong></p>
            <ul style="margin: 0 0 10px 0; padding-left: 20px;">
                <li><strong>🚫 スキップ:</strong> 次の人のターンを飛ばします。</li>
                <li><strong>🔄 リバース:</strong> 進行方向が逆になります。</li>
                <li><strong>➕2 ドロー2:</strong> 次の人が2枚引いてターンを飛ばされます。</li>
            </ul>
            
            <p style="margin: 0 0 4px 0; color: #FBF5B7; font-size: 14px;"><strong>★自分のターンであればいつでも自由に使えるもの</strong></p>
            <ul style="margin: 0 0 20px 0; padding-left: 20px;">
                <li><strong>🌈 ワイルド:</strong> 好きな色を指定して出すことができます。</li>
                <li><strong>🔀 シャッフルワイルド:</strong> 全員の手札を回収してシャッフルし、同じ枚数ずつ配り直します。その後、色を指定できます。</li>
                <li><strong>➕4 ドロー4:</strong> 次の人が4枚引いてターンが飛び、好きな色を指定できます。</li>
            </ul>

            <div style="margin-top: 25px; text-align: center;">
                <button type="button" class="rule-action-btn" onclick="closeRuleModal()">
                    ゲームに戻る
                </button>
            </div>
        </div>
    </div>
</div>

<!-- 🌟 画面右下に常駐する？ボタン -->
<%
    if (unoSession != null && !unoSession.isGameOver()) {
%>
    <button type="button" class="rule-toggle-btn" onclick="openRuleModal()" title="ルールを表示">?</button>
<%
    }
%>

<% if (showColorPicker) { %>
    <!-- 色選択ポップアップ -->
    <div class="clear-modal" style="display: flex; justify-content: center; align-items: center; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0, 0, 0, 0.5); z-index: 9999;">
        <div class="clear-box" style="background: #ffffff; padding: 30px; border-radius: 10px; border: 2px solid #333333; text-align: center; box-shadow: 0 4px 15px rgba(0, 0, 0, 0.3);">
            <h2 class="clear-message" style="color: #333333; margin-top: 0; margin-bottom: 20px;">色を選んでください</h2>
            <form action="<%= request.getContextPath() %>/UnoServlet" method="post">
                <input type="hidden" name="action" value="chooseColor">
                <div style="display: flex; gap: 15px; justify-content: center; margin-top: 20px;">
                    <button type="submit" name="chooseColor" value="Red" class="game-button" style="background: #ef4444; padding: 14px 22px; font-size: 16px;">赤</button>
                    <button type="submit" name="chooseColor" value="Blue" class="game-button" style="background: #3b82f6; padding: 14px 22px; font-size: 16px;">青</button>
                    <button type="submit" name="chooseColor" value="Green" class="game-button" style="background: #10b981; padding: 14px 22px; font-size: 16px;">緑</button>
                    <button type="submit" name="chooseColor" value="Yellow" class="game-button" style="background: #facc15; color: #111; padding: 14px 22px; font-size: 16px;">黄</button>
                </div>
            </form>
        </div>
    </div>
 <% } %>
    <script>
    function toggleMenu() {
        const menu = document.getElementById('dropdownMenu');
        const trigger = document.getElementById('menuTrigger');

        menu.classList.toggle('open');
        trigger.classList.toggle('active');
    }

    window.onclick = function(event) {
        if (!event.target.matches('.menu-trigger') &&
            !event.target.closest('.menu-trigger')) {

            const dropdown = document.getElementById('dropdownMenu');
            const trigger = document.getElementById('menuTrigger');

            if (dropdown && dropdown.classList.contains('open')) {
                dropdown.classList.remove('open');

                if (trigger) {
                    trigger.classList.remove('active');
                }
            }
        }
    };

    // --- CPUターン自動進行用変数 ---
    let cpuTimer = null;

    // --- ① 画面上の「？」ボタン等でルールを開く ---
    function openRuleModal() {
        const modal = document.getElementById('ruleModal');
        if (modal) {
            modal.style.display = 'flex';
            modal.style.setProperty('display', 'flex', 'important');
        }

        // CPUタイマーを一時停止
        if (cpuTimer) {
            clearTimeout(cpuTimer);
            cpuTimer = null;
        }
    }

    // --- ② ルールを閉じる ---
    function closeRuleModal() {
        const modal = document.getElementById('ruleModal');
        if (modal) {
            modal.style.display = 'none';
            modal.style.setProperty('display', 'none', 'important');
        }

        // ルールを閉じたら、CPUターンならタイマー再開
        <% if (unoSession != null && !unoSession.isGameOver()) { %>
            const isMyTurnCheck = <%= isMyTurn %>;
            const isColorSelecting = <%= showColorPicker %>;

            if (!isMyTurnCheck && !isColorSelecting) {
                startCpuTimer();
            }
        <% } %>
    }

    // --- ③ CPUを2秒後に進めるタイマー関数 ---
    function startCpuTimer() {
        if (cpuTimer) {
            clearTimeout(cpuTimer);
        }

        cpuTimer = setTimeout(function() {
            const modal = document.getElementById('ruleModal');
            const firstModal = document.getElementById('firstTimeRuleModal');

            const isRuleOpen = (modal && modal.style.display === 'flex') || 
                               (firstModal && firstModal.style.display === 'flex');

            if (!isRuleOpen) {
                location.href = '<%= request.getContextPath() %>/UnoServlet?action=cpuStep';
            }
        }, 2000);
    }

    // --- ④ すべてのルールモーダルを強制非表示にする関数 ---
    function forceHideAllRules() {
        var firstModal = document.getElementById('firstTimeRuleModal');
        if (firstModal) {
            firstModal.style.display = 'none';
            firstModal.style.setProperty('display', 'none', 'important');
        }

        var oldModal = document.getElementById('ruleModal');
        if (oldModal) {
            oldModal.style.display = 'none';
            oldModal.style.setProperty('display', 'none', 'important');
        }
    }

    // --- ⑤ メニュー画面を表示する関数 ---
    function showGameMenuAndBackground() {
        const hiddenElements = document.querySelectorAll('.game-menu-grid, .back-btn-container');
        hiddenElements.forEach(el => {
            el.style.display = ''; 
        });

        document.body.style.backgroundImage = "url('images/uno_start.jpg')";
        document.body.style.backgroundSize = "cover";
        document.body.style.backgroundPosition = "center";
        document.body.style.backgroundColor = ""; 
    }

    // --- ⑥ 「ゲームを始める！」が押されたときの関数 ---
    function closeFirstRuleModal() {
        forceHideAllRules();
        localStorage.setItem('unoGameStarted', 'true');

        const hiddenElements = document.querySelectorAll('.game-menu-grid, .back-btn-container');
        hiddenElements.forEach(el => {
            el.style.display = ''; 
        });

        showGameMenuAndBackground();

        // モーダルを閉じたら、CPUターンならタイマーをスタート！
        <% if (unoSession != null && !unoSession.isGameOver()) { %>
            const isMyTurnCheck = <%= isMyTurn %>;
            const isColorSelecting = <%= showColorPicker %>;
            if (!isMyTurnCheck && !isColorSelecting) {
                startCpuTimer();
            }
        <% } %>
    }

    // --- ⑦ ページ読み込み時の共通処理 ---
    window.addEventListener('DOMContentLoaded', function() {
        var oldRuleModal = document.getElementById('ruleModal');
        if (oldRuleModal) oldRuleModal.style.display = 'none';

        const gameStarted = <%= hasGameStarted ? "true" : "false" %>;
        var hasPlayedBefore = localStorage.getItem('unoGameStarted') === 'true';
        var isFirstStart = <%= isFirstStart %> ;

        if (!gameStarted) {
            showGameMenuAndBackground(); 
            var modal = document.getElementById('firstTimeRuleModal');
            var ruleText = document.getElementById('ruleTextSection');
            var hasPlayeredBefore = localStorage.getItemi('unoGameStarted') === 'true'; 
            if (modal){
                if(isFirstStart){
                    modal.style.display = 'flex';
                    if(ruleText)ruleText.style.display = 'block';
                 }else{
                 modal.style.display = 'none';
                 if(ruleText)ruleText.style.display = 'none';
                 } 
            }
        }else {
            const hiddenElements = document.querySelectorAll('.game-menu-grid, .back-btn-container');
            hiddenElements.forEach(el => {
                el.style.display = ''; 
            });

            document.body.style.backgroundImage = "none";
            document.body.style.backgroundColor = "#064e3b";
        }

        // CPUタイマー起動判定
        <% if (unoSession != null && !unoSession.isGameOver()) { %>
            const isMyTurnCheck = <%= isMyTurn %>;
            const isColorSelecting = <%= showColorPicker %>;
            if (isFirstStart) {
                // 初回はルールを表示するだけ
            } else if (!isMyTurnCheck && !isColorSelecting) {
                startCpuTimer();
            }
        <% } %>

        // 🌟 「ゲームを始める！」ボタンのクリックを確実に紐付ける
        var startBtn = document.getElementById('startGameBtn');
        if (startBtn) {
            startBtn.addEventListener('click', function(event) {
                event.preventDefault();
                event.stopPropagation();
                localStorage.setItem('unoGameStarted','true');
                closeFirstRuleModal();
            });
        }   
    });

    // --- ⑧ モーダルの外側をクリックしたときの処理 ---
    window.addEventListener('click', function(event) {
        var firstModal = document.getElementById('firstTimeRuleModal');
        if (event.target === firstModal) {
            closeFirstRuleModal();
        }

        var oldModal = document.getElementById('ruleModal');
        if (event.target === oldModal) {
            closeRuleModal();
        }
    });
</script>
    <script>
    // URLに "action=restart" または "action=top" が含まれている場合は、強制的にルールを表示させない
    if (window.location.href.includes('action=restart') || window.location.href.includes('action=top')) {
        window.addEventListener('DOMContentLoaded', function() {
            var firstModal = document.getElementById('firstTimeRuleModal');
            if (firstModal) {
                firstModal.style.display = 'none';
                firstModal.style.setProperty('display', 'none', 'important');
            }
        });
    }
</script>
</body>
</html>