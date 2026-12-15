package dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import model.User;

/**
 * usersテーブルを操作するDAO
 */
public class UsersDAO implements MySQL {
    /**
     * ユーザー名からユーザーを検索する
     *
     * @param userName 検索するユーザー名
     * @return 見つかったUser。存在しない場合はnull
     */
    public User findByUserName(String userName) {

        User user = null;
        // ========================================
        // JDBCドライバを読み込む
        // ========================================
        try {

            Class.forName(DRIVER_CLASS);

        } catch (ClassNotFoundException e) {

            throw new IllegalStateException(
                    "JDBCドライバを読み込めませんでした"
            );
        }
        // ========================================
        // SELECT文
        // ========================================
        String sql =
                "SELECT user_id, user_name, password, icon_id "
                + "FROM users "
                + "WHERE user_name = ?";
        // ========================================
        // データベース接続
        // ========================================
        try (
            Connection conn = DriverManager.getConnection(
                            JDBC_URL,
                            DB_USER,
                            DB_PASS
            );
            PreparedStatement pStmt = conn.prepareStatement(sql)
        ) {
            // ========================================
            // ? にユーザー名を設定
            // ========================================
            pStmt.setString(1, userName);
            // ========================================
            // SELECT実行
            // ========================================
            try (
                ResultSet rs =
                        pStmt.executeQuery()
            ) {
                // ユーザーが存在する場合
                if (rs.next()) {
                    int user_id = rs.getInt("user_id");
                    
                    String user_name = rs.getString("user_name");
                    
                    String password = rs.getString("password");
                    
                    String icon_id = rs.getString("icon_id"
);
                    // ========================================
                    // Userインスタンスを生成
                    // ========================================
                    user = new User(
                    		user_id,
                    		user_name,
                    		password,
                    		icon_id
                    );
                }
            }
        } catch (SQLException e) {

            e.printStackTrace();

            return null;
        }
        return user;
    }
    /**
     * ユーザーIDからユーザーを検索する
     *
     * パスワードは取得しない。
     *
     * @param userId 検索するユーザーID
     * @return 見つかったUser。存在しない場合はnull
     */
    public User findById(int userId) {

        User user = null;

        // ========================================
        // JDBCドライバを読み込む
        // ========================================
        try {

            Class.forName(DRIVER_CLASS);

        } catch (ClassNotFoundException e) {

            throw new IllegalStateException(
                    "JDBCドライバを読み込めませんでした"
            );
        }
        // ========================================
        // SELECT文
        // ========================================
        String sql =
                "SELECT user_id, user_name, icon_id "
                + "FROM users "
                + "WHERE user_id = ?";
        // ========================================
        // データベース接続
        // ========================================
        try (
            Connection conn =
                    DriverManager.getConnection(
                            JDBC_URL,
                            DB_USER,
                            DB_PASS
                    );

            PreparedStatement pStmt = conn.prepareStatement(sql)
        ) {
            // ========================================
            // ? にユーザーIDを設定
            // ========================================
            pStmt.setInt(1, userId);
            // ========================================
            // SELECT実行
            // ========================================
            try (
                ResultSet rs = pStmt.executeQuery()) {
                if (rs.next()) {
                    int    user_id   = rs.getInt("user_id");
                    String user_name = rs.getString("user_name");
                    String icon_id   = rs.getString("icon_id");
                    // ========================================
                    // パスワードなしのコンストラクタを使用
                    // ========================================
                    user = new User(
                    		user_id,
                    		user_name,
                    		icon_id
                    );
                }
            }
        } catch (SQLException e) {

            e.printStackTrace();

            return null;
        }


        return user;
    }

    /**
     * 新しいユーザーを登録する
     *
     * @param user 登録するユーザー情報
     * @return 登録成功ならtrue、失敗ならfalse
     */
    public boolean registerUser(User user) {
        // ========================================
        // JDBCドライバを読み込む
        // ========================================
        try { 
        	Class.forName(DRIVER_CLASS);
        } catch (ClassNotFoundException e) {
            throw new IllegalStateException(
                    "JDBCドライバを読み込めませんでした"
            );
        }
        // ========================================
        // INSERT文
        // ========================================
        String sql =
                "INSERT INTO users "
                + "(user_name, password, icon_id) "
                + "VALUES (?, ?, ?)";
        // ========================================
        // データベース接続
        // ========================================
        try (
            Connection conn = DriverManager.getConnection(
                            JDBC_URL,
                            DB_USER,
                            DB_PASS
           );
            PreparedStatement pStmt = conn.prepareStatement(sql)) {
            	// ========================================
            	// ? に値を設定
            	// ========================================
            	pStmt.setString(1, user.getUserName());

            	pStmt.setString(2, user.getPassword());

            	pStmt.setString(3, user.getIconId());

            	// ========================================
            	// INSERT実行
            	// ========================================
            	int result = pStmt.executeUpdate();
            	// 1件以上登録できた場合
            	if (result >= 1) {
            		return true;
            }

        } catch (SQLException e) {

            e.printStackTrace();

            return false;
        }

        // 1件も登録されなかった場合
        return false;
    }
}