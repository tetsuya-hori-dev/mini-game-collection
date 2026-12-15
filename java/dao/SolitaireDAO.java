package dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import model.SolitaireTime;


public class SolitaireDAO implements MySQL{
	//自己ベストタイムの保存メソッド
	public boolean saveBestTime(int user_id, String game_id, Double clearTimeSeconds) {
		//JDBCドライバを読み込む
		try {
			Class.forName(DRIVER_CLASS);
		//読み込め無かった時の処理
		}catch (ClassNotFoundException e) {
			throw new IllegalStateException("JDBCドライバを読み込めませんでした");
		}
		// トランザクション制御や確実にクローズを行うため、tryの外でConnectionを宣言
		Connection conn = null;
		//データベース接続
		try {
			// データベースに接続
			conn = DriverManager.getConnection(JDBC_URL, DB_USER, DB_PASS);
			// 自動コミットをオフにしてトランザクションを開始
			conn.setAutoCommit(false);
			//データがあるか確認
			String sql = "SELECT best_time_seconds FROM solitaire_times WHERE user_id = ? AND game_id = ?";
			boolean isExist = false;
			double bestTime = 0.0;

			try(PreparedStatement pStmt = conn.prepareStatement(sql)){
				pStmt.setInt(1, user_id);
				pStmt.setString(2, game_id);
		
				try(ResultSet rs = pStmt.executeQuery()){
					if(rs.next()) {
						isExist = true;
						bestTime = rs.getDouble("best_time_seconds");
					}
				}
			}
			//既存データがある場合の処理
			if(isExist) {
				// 今回のクリアタイムがこれまでのベストタイムより速い場合のみ更新
				if(clearTimeSeconds < bestTime) {
					String updateSql = "UPDATE solitaire_times SET best_time_seconds = ? WHERE user_id = ? AND game_id = ?";
					try(PreparedStatement updateStmt = conn.prepareStatement(updateSql)){
						updateStmt.setDouble(1, clearTimeSeconds);
						updateStmt.setInt(2, user_id);
						updateStmt.setString(3, game_id);
						updateStmt.executeUpdate();
				
					}
				}
			}else {
		
				//データがない時の処理。新レコード追加。
				String insertSql = "INSERT INTO solitaire_times(user_id, game_id, best_time_seconds) VALUES(?, ?, ?)";
				try(PreparedStatement insertStmt = conn.prepareStatement(insertSql)){
					insertStmt.setInt(1, user_id);
					insertStmt.setString(2, game_id);
					insertStmt.setDouble(3, clearTimeSeconds);
					insertStmt.executeUpdate();
				}
			}
			//全て成功したらコミット
			conn.commit();
			return true;
	
		}catch (SQLException e) {
			e.printStackTrace();
			// 途中でエラーが発生した場合はロールバック（変更をなかったことにする）
			if (conn != null) {
				try {
					conn.rollback();
				} catch (SQLException ex) {
					ex.printStackTrace();
				}
			}
			return false;
		} finally {
			//最後に必ずコネクションを閉じる
			if (conn != null) {
				try {
					conn.close();
				} catch (SQLException e) {
					e.printStackTrace();
				}
			}
		}
	}
	//特定のユーザーのベストタイムを取得するメソッド
	public double getBestTime(int user_id, String game_id) {
		// JDBCドライバを読み込む
		try {
			Class.forName(DRIVER_CLASS);
		}catch (ClassNotFoundException e) {
			throw new IllegalStateException("JDBCドライバを読み込めませんでした");
		}
		
		String sql = "SELECT best_time_seconds FROM solitaire_times WHERE user_id = ? AND game_id = ?";
		try (Connection conn= DriverManager.getConnection(JDBC_URL, DB_USER, DB_PASS);
				PreparedStatement pStmt = conn.prepareStatement(sql)){
			pStmt.setInt(1, user_id);
			pStmt.setString(2, game_id);
			
			try(ResultSet rs = pStmt.executeQuery()){
				// データが見つかったらクリアタイムを返す
				if(rs.next()) {
					return rs.getDouble("best_time_seconds");
				}
			}
		}catch(SQLException e){
			e.printStackTrace();
		}
		// データが存在しない場合のデフォルト値
		return 0.0;
	}
	//ランキングデータを取得するメソッド
	public List<SolitaireTime> getRanking(String game_id, int limit){
		List<SolitaireTime> rankingList = new ArrayList<>();
		//JDBCドライバを読み込む
		try {
			Class.forName(DRIVER_CLASS);
		}catch (ClassNotFoundException e) {
			throw new IllegalStateException("JDBCドライバを読み込めませんでした");
		}
		//タイムテーブルとユーザー情報の統合。
		//クリアタイムが速い順に並べて指定人数分だけ取得
		String sql = "SELECT u.user_name, s.best_time_seconds " + 
					 "FROM solitaire_times s " +
					 "JOIN users u ON s.user_id = u.user_id " + 
					 "WHERE s.game_id = ? " +
					 "ORDER BY s.best_time_seconds ASC " + 
					 "LIMIT ?";
		
		//データベース接続
		try (Connection conn= DriverManager.getConnection(JDBC_URL, DB_USER, DB_PASS);
			PreparedStatement pStmt = conn.prepareStatement(sql)){
			
			pStmt.setString(1, game_id);
			pStmt.setInt(2, limit);
		
			try(ResultSet rs = pStmt.executeQuery()){
				// 取得した結果を上から順番にリストに詰めていく
				while(rs.next()) {
					String userName = rs.getString("user_name");
					double clearTime = rs.getDouble("best_time_seconds");
					// モデルクラスにデータを格納してリストに追加
					SolitaireTime ran = new SolitaireTime(userName, clearTime);
					rankingList.add(ran);
				}
			}
		}catch(SQLException e){
			e.printStackTrace();
		}
		
		return rankingList;
			
	}
}