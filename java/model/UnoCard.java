package model;

//カードの色を表す列挙型
enum UnoColor {Red, Blue, Green, Yellow, Wild}

//カードの種類を表す列挙型
enum UnoCardType {
 Number, Skip, Reverse, Draw_2, Wild, Wild_draw_four, Wild_shuffle;

 public boolean isSymbolOnly() {
     return this == Skip || this == Reverse || this == Draw_2|| this == Wild_shuffle;
 }
}

public class UnoCard {
	private UnoColor color;
    private UnoCardType type;
    private int number;

    // コンストラクタ
    public UnoCard(UnoColor color, UnoCardType type, int number) {
        this.color = color;
        this.type = type;
        
        // ワイルド系カードなど数字を持たない記号カードの場合の判定とダミー値(-1)の設定
        if (type == UnoCardType.Wild || type == UnoCardType.Wild_draw_four || type.isSymbolOnly()) {
            this.number = -1; // ダミー値
        } else {
            this.number = number;
        }
    }
    
    public UnoColor getColor() {
        return this.color;
    }
    
    public UnoCardType getType() {
        return this.type;
    }
    
    public int getNumber() {
    	return this.number;
    }
    
    public boolean isWildCard() {
        return this.color == UnoColor.Wild || 
               this.type == UnoCardType.Wild || 
               this.type == UnoCardType.Wild_draw_four ||
               this.type == UnoCardType.Wild_shuffle; 
    }
    
    public String getImagePath() {
        // ワイルド系カードの処理
        if (this.color == UnoColor.Wild) {
            switch (this.type) {
                case Wild:
                    return "UNOimages/Wild_Card_Empty.png";
                case Wild_draw_four:
                    return "UNOimages/Wild_Card_Draw_4.png";
                case Wild_shuffle:
                    return "UNOimages/Shuffle Wild.png";
                default:
                    return "UNOimages/backuno.png";
            }
        }

        // 数字カードの処理 (例: red_7.png など)
        if (this.type == UnoCardType.Number) {
            return "UNOimages/" + this.color.name() + "_" + this.number + ".png";
        }

        // 記号カード（スキップ、リバース、ドロー2）の処理 (例: blue_skip.png など)
        return "UNOimages/" + this.color.name() + "_" + this.type.name() + ".png";
    }
}