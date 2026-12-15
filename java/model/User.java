package model;

public class User {
	   private int user_id;
	   private String user_name;
	   private String password;
	   private String icon_id;

	//  引数で受け取った値でメンバ変数を初期化するコンストラクター
	   public User(int user_id,String user_name, String password, String icon_id) {
		   this.user_id = user_id;
		   this.user_name = user_name;         // ユーザー名をメンバ変数に代入
	       this.password = password; // パスワードをメンバ変数に代入
	       this.icon_id = icon_id;     // アイコンをメンバ変数に代入
	    }   
	   
	   public User(int user_id, String user_name, String icon_id) {
	        this.user_id = user_id;//findByIdで使うのでパスワードはなし
	        this.user_name = user_name;
	        this.icon_id = icon_id;
	   }
	   
	   public int getUserId() {
		    return user_id;
		}
	   public String getUserName() {
	        return user_name;
	    }
	   public String getPassword() {
	        return password;
	    }
	   public String getIconId() {
	        return icon_id;
	    }
	   
	}
	
