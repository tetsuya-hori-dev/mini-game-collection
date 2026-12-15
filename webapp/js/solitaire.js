/**
 * 
 */
//ドラッグがどんな形で終わっても、ブラウザの見えないロック（膜）を確実に解除する
document.addEventListener("dragend", function(event) {
    // ドラッグ終了時にブラウザの標準的なお掃除処理を強制実行させる
    if (event.dataTransfer) {
        event.dataTransfer.clearData();
    }
});
// ドラッグ中の許可
function allowDrop(event) {
    event.preventDefault();
}

// 掴んだカードの情報を一時的に保存するための変数（メモリリークを防ぐ安全なオブジェクト）
let draggedCardInfo = null;

// 【修正ポイント】画面全体のdocumentではなく、個別のドラッグ開始イベントに限定
function handleDragStart(event) {
    // <img> がドラッグされても、親の .card 要素を確実に取得する
    const cardElement = event.target.closest(".card");
    
    if (cardElement) {
        const dataSource = cardElement.getAttribute("data-source");
        let info = {};
		        
        if (dataSource === "waste") {
            info = { source: "waste" };
        } else if (dataSource === "foundation") {
            const suit = cardElement.getAttribute("data-suit");
            info = { source: "foundation", suit: suit };
        } else {
            const col = cardElement.getAttribute("data-col");
            const index = cardElement.getAttribute("data-index");
            info = { source: "tableau", col: col, index: index };
        }
        
        // ブラウザのデータ転送オブジェクトにセット
        event.dataTransfer.setData("text/plain", JSON.stringify(info));
        // バックアップとして変数にも記憶（古いブラウザや転送バグ対策）
        draggedCardInfo = info;
    }
}

// ドロップされたとき
function dropCard(event, targetType, targetIndex) {
    event.preventDefault();
    
    // データ転送オブジェクト、またはバックアップ変数からデータを取得
    let dataText = event.dataTransfer.getData("text/plain");
    let data = null;
    
    if (dataText) {
        data = JSON.parse(dataText);
    } else if (draggedCardInfo) {
        data = draggedCardInfo;
    }
	
    // データが空、または移動先がなければ処理を安全にキャンセル
    if (!data || !targetType) {
        draggedCardInfo = null;
        return;
    }
	
    // どこから動かされたか（ソース）によって送信処理を分ける
    if (data.source === "waste") {
        sendWasteMoveRequest(targetType, targetIndex);
    } else if (data.source === "foundation") {
        if (targetType === "tableau") {
             sendFoundationMoveRequest(data.suit, targetIndex);
        }
    } else {
        // 元の場所（自分自身の列）に戻した場合は送信せず終了
        if (data.source === "tableau" && targetType === "tableau" && data.col == targetIndex) {
            draggedCardInfo = null;
            return;
        }
        sendMoveRequest(data.col, data.index, targetType, targetIndex);
    }
    
    // 使用が終わったらデータをお掃除（メモリ解放）
    draggedCardInfo = null;
}

// 【重要】画面リロード時のゴミ残りを防ぐため、送信直前にすべてのイベントを安全にシャットダウンする関数
function safeSubmitForm(form) {
    // フォーム送信直前にブラウザのお掃除を実行させて膜ロックを完璧に防ぐ
    if (window.event && window.event.dataTransfer) {
        window.event.dataTransfer.clearData();
    }
    document.body.appendChild(form);
    form.submit();
}

// サーブレットへ移動情報をPOST送信する関数
function sendMoveRequest(fromCol, fromIndex, targetType, targetIndex) {
    const form = document.createElement("form");
    form.action = "SolitaireServlet";
    form.method = "post";

    createHiddenInput(form, "action", "moveCard");
    createHiddenInput(form, "fromCol", fromCol);
    createHiddenInput(form, "fromIndex", fromIndex);
    createHiddenInput(form, "targetType", targetType);
    createHiddenInput(form, "targetIndex", targetIndex);

    safeSubmitForm(form); // 💡安全な送信関数へ変更
}

// 捨て札から移動する場合のPOST送信関数
function sendWasteMoveRequest(targetType, targetIndex) {
    const form = document.createElement("form");
    form.action = "SolitaireServlet";
    form.method = "post";

    createHiddenInput(form, "action", "moveWaste");
    createHiddenInput(form, "fromSource", "waste");
    createHiddenInput(form, "targetType", targetType);
    createHiddenInput(form, "targetIndex", targetIndex);

    safeSubmitForm(form); // 💡安全な送信関数へ変更
}

// 組札から移動する場合のPOST送信関数
function sendFoundationMoveRequest(fromSuit, targetIndex) {
    const form = document.createElement("form");
    form.action = "SolitaireServlet";
    form.method = "post";

    createHiddenInput(form, "action", "moveFoundation");
    createHiddenInput(form, "formSuit", fromSuit);
    createHiddenInput(form, "targetIndex", targetIndex);
    createHiddenInput(form, "targetType", "tableau");

    safeSubmitForm(form); // 💡安全な送信関数へ変更
}

function createHiddenInput(form, name, value) {
    const input = document.createElement("input");
    input.type = "hidden";
    input.name = name;
    input.value = value;
    form.appendChild(input);
}