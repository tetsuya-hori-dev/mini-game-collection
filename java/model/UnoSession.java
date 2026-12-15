package model;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class UnoSession {

    private UnoCard topCard;
    private UnoColor currentColor;
    private final Map<String, List<UnoCard>> hands = new HashMap<>();
    private List<Player> players = new ArrayList<>();
    private int currentTurnIndex = 0;
    private boolean isClockwise = true; // true: 順方向, false: 逆方向
    private boolean waitingForColorSelection = false;
    private boolean gameOver = false;
    private final List<String> rankingList = new ArrayList<>();
    private final List<UnoCard> deck = new ArrayList<>();
    private final List<UnoCard> discardPile = new ArrayList<>();
    private boolean hasDrawnThisTurn = false;
    private boolean isUnoWaiting = false;
    private boolean pendingSkipForWildDraw4 = false;
    private final Map<String, Boolean> unoDeclaredMap = new HashMap<>();
    private String lastActionEffect = null;

    //プレイヤーリストを受け取るコンストラクタ
    public UnoSession(List<Player>players) {
        prepareGame(players);
    }
    
    public UnoSession() {
        super();
    }

    public void prepareGame(List<Player> players) {
        this.players = new ArrayList<>(players);
        List<String> names = new ArrayList<>();
        for (Player p : players) {
            names.add(p.getPlayerId());
        }
        initializeGame(names);
    }
    //UNOのゲーム開始時に、進行状態の変数を初期化し、山札の生成・シャッフル、各プレイヤーへの手札配布（7枚ずつ）、および最初の場札（トップカードと有効な色）の設定を一括で行う
    private void initializeGame(List<String> playerNames) {
        currentTurnIndex = 0;
        isClockwise = true;
        gameOver = false;
        rankingList.clear();
        hands.clear();
        deck.clear();
        discardPile.clear();
        unoDeclaredMap.clear();

        createDeck();
        Collections.shuffle(deck);

        for (String name : playerNames) {
            List<UnoCard> hand = new ArrayList<>();
            for (int i = 0; i < 7; i++) {
                if (!deck.isEmpty()) hand.add(deck.remove(0));
            }
            hands.put(name, hand);
        }

        if (!deck.isEmpty()) {
            topCard = deck.remove(0);
            currentColor = (topCard.isWildCard() || topCard.getColor() == UnoColor.Wild) 
                ? UnoColor.Red 
                : topCard.getColor();
        }
    }
    //UNOカードを生成し、山札リストに追加する
    private void createDeck() {
        UnoColor[] colors = {UnoColor.Red, UnoColor.Blue, UnoColor.Green, UnoColor.Yellow};
        
        for (UnoColor color : colors) {
            // 「0」のカード：各色1枚ずつ
            deck.add(new UnoCard(color, UnoCardType.Number, 0));
            
            // 「1～9」のカード：各色・各数字2枚ずつ
            for (int i = 1; i <= 9; i++) {
                deck.add(new UnoCard(color, UnoCardType.Number, i));
                deck.add(new UnoCard(color, UnoCardType.Number, i));
            }
            
            // 記号カード：各色2枚ずつ（スキップ、リバース、ドロー2）
            for (int i = 0; i < 2; i++) {
                deck.add(new UnoCard(color, UnoCardType.Skip, -1));
                deck.add(new UnoCard(color, UnoCardType.Reverse, -1));
                deck.add(new UnoCard(color, UnoCardType.Draw_2, -1));
            }
        }
        
        // ワイルド・ワイルドドロー4：各4枚ずつ
        for (int i = 0; i < 4; i++) {
            deck.add(new UnoCard(UnoColor.Wild, UnoCardType.Wild, -1));
            deck.add(new UnoCard(UnoColor.Wild, UnoCardType.Wild_draw_four, -1));
        }
        
        // ワイルドシャッフルカード：合計1枚
        deck.add(new UnoCard(UnoColor.Wild, UnoCardType.Wild_shuffle, -1));
    }
    
    //現在のターン（手番）が回ってきているプレイヤーのオブジェクト自体を返すメソッド
    //プレイヤーのリスト（players）が空（誰も参加していない状態）であれば安全のために null を返し、空でなければ現在のターンの番号（currentTurnIndex）に該当するプレイヤーをリストから取得して返す
    public Player getCurrentPlayer() {
        return players.isEmpty() ? null : players.get(currentTurnIndex);
    }
    
    //現在の手番であるプレイヤーのID（識別子・文字列）を返すメソッド
    //もしプレイヤーが存在していればそのID（getPlayerId()）を取り出して返し、誰もいなければ null を返す
    public String getCurrentTurnUser() {
        Player p = getCurrentPlayer();
        return p != null ? p.getPlayerId() : null;
    }

    //現在のプレイヤーインデックスを、進行方向やスキップ状態を考慮して次の人に更新する。
    private void nextTurn() {
        if (players.isEmpty()) return;
        int loopCount = 0;
        do {
            if (isClockwise) {
                currentTurnIndex = (currentTurnIndex + 1) % players.size();
            } else {
                currentTurnIndex = (currentTurnIndex - 1 + players.size()) % players.size();
            }
            
            if (++loopCount > players.size()) break;
            
            if (!rankingList.contains(players.get(currentTurnIndex).getPlayerId())) {
                break;
            }
        } while (rankingList.size() < players.size());
    }
    
    //実際のゲームのターン進行インデックスを進めることなく、次に手番が回るプレイヤーのIDを読む。
    private String getNextPlayerId() {
        if (players.isEmpty()) return null;
        int tempIndex = currentTurnIndex;
        int step = isClockwise ? 1 : -1;
        int loop = 0;
        do {
            tempIndex = (tempIndex + step + players.size()) % players.size();
            String pid = players.get(tempIndex).getPlayerId();
            if (!rankingList.contains(pid)) {
                return pid;
            }
            loop++;
        } while (loop < players.size());
        return null;
    }
    
    //手札のカードが現在の場札に対してルール上出すことができるかを判定する
    public boolean canPlayCard(UnoCard card) {
        if (topCard == null) return false;
        if (card.isWildCard() || card.getColor() == currentColor) return true;
        
        return (card.getType() == UnoCardType.Number && topCard.getType() == UnoCardType.Number && card.getNumber() == topCard.getNumber()) ||
               (card.getType() != UnoCardType.Number && card.getType() == topCard.getType());
    }
   
    //指定したカードを場に出して効果を適用し、特殊効果の処理や上がりの判定を行う
    public boolean playCard(String playerId, int cardIndex) {
        List<UnoCard> hand = hands.get(playerId);
        if (hand == null || cardIndex < 0 || cardIndex >= hand.size()) return false;

        UnoCard card = hand.get(cardIndex);
        if (!canPlayCard(card)) return false;

        // 手札からカードを抜いて場に出す
        hand.remove(cardIndex);
        if (topCard != null) {
            discardPile.add(topCard);
        }
        topCard = card;

        String nextPlayerId = getNextPlayerId();

        // 特殊カードの効果適用
        boolean skipNext = false;
        if (card.getType() == UnoCardType.Draw_2) {
            forceDrawCardsForTarget(nextPlayerId, 2);
            skipNext = true; // 引いた人のターンをスキップ
            lastActionEffect = "+2 DRAW!";
        } else if (card.getType() == UnoCardType.Wild_draw_four) {
            forceDrawCardsForTarget(nextPlayerId, 4);
            pendingSkipForWildDraw4 = true; // ワイルドドロー4専用のスキップフラグを立てる
            lastActionEffect = "WILD +4!";
        } else if (card.getType() == UnoCardType.Reverse) {
            // 回転方向を反転
            isClockwise = !isClockwise;
            lastActionEffect = "REVERSE!";
        } else if (card.getType() == UnoCardType.Skip) {
            skipNext = true;
            lastActionEffect = "SKIP";
        } else if (card.getType() == UnoCardType.Wild_shuffle) {
            executeShuffleWild();
            lastActionEffect = "SHUFFLE WILD!";
        }else {
        	lastActionEffect = null;//通常カードなどの場合は消す
        }

        // ワイルドカードの色選択フラグまたは色の確定
        if (card.isWildCard()) {
            waitingForColorSelection = true;
        } else {
            currentColor = card.getColor();
        }

        // 手札が0枚になった（あがろうとした）ときの判定
        if (hand.isEmpty()) {
            boolean declared = hasDeclaredUno(playerId);

            if (!declared) {
                System.out.println(playerId + " はUNO宣言をし忘れていたため、ペナルティで2枚引きます！");
                for (int i = 0; i < 2; i++) {
                    refreshDeckIfNeeded();
                    if (!deck.isEmpty()) {
                        hand.add(deck.remove(0));
                    }
                }  
                unoDeclaredMap.remove(playerId);
                isUnoWaiting = false;
                
            } else {
                //上がり（ランキングに追加）
            	if(!rankingList.contains(playerId)) {
            		rankingList.add(playerId);
                }
            	//終了判定を行う
                checkGameEnd();
                
             // 上がったプレイヤーは手札がないため、通常のUNO残り1枚チェック等をスキップしてターンを進める
                hasDrawnThisTurn = false;
                if (!waitingForColorSelection && !gameOver) {
                    nextTurn();
                    if (skipNext) {
                        nextTurn();
                    }
                }
                return true;
            }
        }

        // 次のターンへ進む処理 ＆ 残り1枚になったプレイヤーのUNO待ち受け設定
        // ※ ワイルドドロー4の場合は色選択後に処理するため、waitingForColorSelectionがtrueの間はここでは進めない
        if (!waitingForColorSelection && !gameOver) {
            if (hand.size() == 1) {
                isUnoWaiting = true;
                unoDeclaredMap.put(playerId, false);
            } else {
                isUnoWaiting = false;
            }
            
            // 通常のターン進行
            nextTurn();

            // スキップ系カードの場合、もう一度 nextTurn() を呼んで次の人を飛ばす
            if (skipNext) {
                nextTurn();
            }
        }

        hasDrawnThisTurn = false;
        return true;
    }
    
    //ワイルドシャッフルに関する処理
    private void executeShuffleWild() {
        List<UnoCard> allCardsPool = new ArrayList<>();
        for (Map.Entry<String, List<UnoCard>> entry : hands.entrySet()) {
            if (!rankingList.contains(entry.getKey())) {
                allCardsPool.addAll(entry.getValue());
                entry.getValue().clear();
            }
        }
        Collections.shuffle(allCardsPool);

        // 現在のプレイヤーの次の人から1枚ずつ配る
        int targetIndex = currentTurnIndex;
        int step = isClockwise ? 1 : -1;
        
        while (!allCardsPool.isEmpty()) {
            targetIndex = (targetIndex + step + players.size()) % players.size();
            String pid = players.get(targetIndex).getPlayerId();
            if (!rankingList.contains(pid)) {
                hands.get(pid).add(allCardsPool.remove(0));
            }
        }
        System.out.println("シャッフルワイルド発動：全員の手札を集めて再配布しました。");
    }

    //プレイヤーが山札からカードを1枚引いて自分の手番を終了する（パスする）
    public boolean drawCard(String playerId) {
        if (hasDrawnThisTurn) return false;
        List<UnoCard> hand = getUserHand(playerId);
        if (hand == null) return false;

        refreshDeckIfNeeded();
        if (deck.isEmpty()) return false;

        hand.add(deck.remove(0));
        hasDrawnThisTurn = true;
        return true;
    }
   
    //プレイヤーが自分の手番をパスし、次のプレイヤーへ手番を移行する
    public boolean passTurn(String playerId) {
        Player current = getCurrentPlayer();
        //自分の手番であり、かつ「そのターンにすでにカードを引いている」場合のみパスを許可
        if (current == null || !current.getPlayerId().equals(playerId)) return false;
        if (!hasDrawnThisTurn) return false; //カードを引いていなければパスできない

        hasDrawnThisTurn = false;
        nextTurn();
        return true;
    }
    
    //ワイルド系カードによって新しく指定された有効色をゲーム状態にセットし、必要に応じてワイルドドロー4やワイルドシャッフルの特殊効果を実行する
    public void handleWildCard(String chosenColor) {
        try {
            currentColor = UnoColor.valueOf(chosenColor);
        } catch (IllegalArgumentException e) {
            currentColor = UnoColor.Red;
        }
        waitingForColorSelection = false;
        
        lastActionEffect = "COLOR: " + currentColor.name().toUpperCase();
        
        // 通常の次の人へ移動
        nextTurn();
        
        // ワイルドドロー4だった場合は、カードを引いた人の番をさらにスキップする
        if (pendingSkipForWildDraw4) {
            nextTurn();
            pendingSkipForWildDraw4 = false; // フラグをリセット
        }
    }
    //playerまたはCPUプレイヤーの全員が手札をなくして上がりを完了したかを判定し、条件を満たした場合は、未完了のプレイヤーをランキングに追加してゲームオーバー状態へ移行させる
    private void checkGameEnd() {
        String humanPlayerName = "";
        for (Player p : players) {
            if (p instanceof HumanPlayer) {
                humanPlayerName = p.getPlayerId();
                break;
            }
        }

        boolean humanFinished = rankingList.contains(humanPlayerName);

        int totalCpuCount = 0;
        for (Player p : players) {
            if (!p.getPlayerId().equals(humanPlayerName)) {
                totalCpuCount++;
            }
        }

        int finishedCpuCount = 0;
        for (String id : rankingList) {
            if (!id.equals(humanPlayerName)) {
                finishedCpuCount++;
            }
        }

        boolean allCpuFinished = (finishedCpuCount >= totalCpuCount);

        if (humanFinished || allCpuFinished) {
            for (Player p : players) {
                String id = p.getPlayerId();
                if (!rankingList.contains(id)) {
                    rankingList.add(id);
                }
            }
            gameOver = true;
        }
    }

    public boolean isGameOver() { return gameOver; }

    public List<String> getRanking() {
        if (gameOver) {
            players.stream().map(Player::getPlayerId).filter(id -> !rankingList.contains(id)).forEach(rankingList::add);
        }
         // IDのリストを「表示用の名前（getName）」のリストに変換して返す
            List<String> displayRanking = new ArrayList<>();
            for (String id : rankingList) {
                String displayName = id; // 万が一見つからない場合の保険
                for (Player p : players) {
                    if (p.getPlayerId().equals(id)) {
                        displayName = p.getName();
                        break;
                    }
                }
                displayRanking.add(displayName);
            }
            return displayRanking;
        }

    public List<Player> getPlayers() { return players; }
    public Map<String, List<UnoCard>> getHands() { return hands; }
    public List<UnoCard> getUserHand(String playerId) { return hands.get(playerId); }
    public int getUserHandSize(String playerId) {
        List<UnoCard> hand = hands.get(playerId);
        return hand != null ? hand.size() : 0;
    }
    public UnoCard getTopCard() { return topCard; }
    public UnoColor getCurrentColor() { return currentColor; }
    public boolean isWaitingForColorSelection() { return waitingForColorSelection; }
    public boolean isClockwise() { return isClockwise; }
    public boolean hasDrawnThisTurn() {return hasDrawnThisTurn;}
    
    //playerのUNO宣言を記録し、その待機状態を解除する
    public void declareUno(String playerId) {
    	if(!hasDeclaredUno(playerId)) {
            unoDeclaredMap.put(playerId, true);
            isUnoWaiting = false;
            this.lastActionEffect = "UNO!";
        }
    }
    
    //指定されたプレイヤーがUNO宣言をすでにしているかどうかを確認する（判定する）
    public boolean hasDeclaredUno(String playerId) {
        return unoDeclaredMap.getOrDefault(playerId, false);
    }
    
    public boolean isUnoWaiting() { return isUnoWaiting; }
    
    //指定したプレイヤーに強制的にカードを一定枚数ひかせる。
    private void forceDrawCardsForTarget(String targetPlayerId, int count) {
        if (targetPlayerId == null || rankingList.contains(targetPlayerId)) return;
        List<UnoCard> targetHand = hands.get(targetPlayerId);
        if (targetHand == null) return;

        for (int i = 0; i < count; i++) {
            refreshDeckIfNeeded();
            if (deck.isEmpty()) break;
            targetHand.add(deck.remove(0));
        }
    }
    //CPUの手番を1ステップ実行し、さらに続けてCPUのターンを継続するか判定する
    public boolean processCpuTurnStep() {
        if (gameOver || waitingForColorSelection) return false;
        Player current = getCurrentPlayer();
        if (current instanceof UnoCpuPlayer) {
            ((UnoCpuPlayer) current).executeTurn(this);
        } else {
            return false;
        }
        return !gameOver && !waitingForColorSelection && getCurrentPlayer() instanceof UnoCpuPlayer;
    }
    //山札が枯渇した際に、捨て札を再利用して新しい山札を自動的に補充する
    private void refreshDeckIfNeeded() {
        if (deck.isEmpty() && !discardPile.isEmpty()) {
            UnoCard top = discardPile.remove(discardPile.size() - 1);
            deck.addAll(discardPile);
            discardPile.clear();
            discardPile.add(top);
            Collections.shuffle(deck);
        }
    }
    
    public String getLastActionEffect() {
    	return lastActionEffect;
    }
    public void clearLastActionEffect() {
    	this.lastActionEffect = null;
    }
}