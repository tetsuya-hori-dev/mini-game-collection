package dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import model.Game;
import model.GameType;


public class GameDAO implements MySQL{
	
	public List<Game> findAll(){
		List<Game> gameList = new ArrayList<>();
	//JDBCドライバを読み込む
	try {
			Class.forName(DRIVER_CLASS);
		}catch (ClassNotFoundException e) {
			throw new IllegalStateException("JDBCドライバを読み込めませんでした");
	}
	try (Connection conn
			= DriverManager.getConnection(JDBC_URL, DB_USER, DB_PASS);) {
		//セレクト文を準備
		String sql = "SELECT clear_time FROM best_times WHERE user_id = ? AND game_id = ?";
		PreparedStatement stmt = conn.prepareStatement(sql);
		ResultSet rs = stmt.executeQuery(); // SQL実行
		
		while (rs.next()) {
			String game_id = rs.getString("ID");
			String game_name = rs.getString("NAME");
			String typeStr = rs.getString("TYPE");
			GameType game_type = GameType.valueOf(typeStr);
			Game game = new Game(game_id, game_name, game_type);
			gameList.add(game);
		}
	} catch (SQLException e) {
		e.printStackTrace();
		return null;
	}
	return gameList;
}

	
	
	public boolean create(Game game) {
	//JDBCドライバを読み込む
		try {
			Class.forName(DRIVER_CLASS);
		}catch (ClassNotFoundException e) {
			throw new IllegalStateException("JDBCドライバを読み込めませんでした");
		}
	//データベース接続
		try (Connection conn
				= DriverManager.getConnection(JDBC_URL, DB_USER, DB_PASS);) {
	//INSERT文の準備(idは自動連番ので指定しないで良い)
		String sql = "INSERT INTO games(NAME, TYPE) VALUES(?, ?)";
		PreparedStatement pStmt = conn.prepareStatement(sql);
		
	//INSERT文中の「？」に使用する値を設定してSQL文を完成
		pStmt.setString(1, game.getGameName());
		pStmt.setString(2, game.getGameType().name());
		
	//INSERT文を実行(resultには追加された行数が代入される)
		int result = pStmt.executeUpdate();
		if(result != 1) {
			return false;
		}
		}catch (SQLException e) {
			e.printStackTrace();
			return false;
		}
		return true;
		
	}
	
	
	
	public Game findById(String gameId){
		Game game = null;
		
		try {
			Class.forName(DRIVER_CLASS);
		} catch (ClassNotFoundException e) {
			throw new IllegalStateException("ドライバを読み込めませんでした");
		}
		try (Connection conn = DriverManager.getConnection(JDBC_URL, DB_USER, DB_PASS)) {
			//SELECT文を準備		
			String sql = "SELECT Id, name, type FROM games WHERE id = ?";

			PreparedStatement pStmt = conn.prepareStatement(sql);
			pStmt.setString(1, gameId);

			ResultSet rs = pStmt.executeQuery();

			if(rs.next()) {

				String game_id = rs.getString("game_id");
				String game_name = rs.getString("game_name");
				String typeStr = rs.getString("game_type");
				GameType game_type = GameType.valueOf(typeStr);

				game = new Game(game_id, game_name, game_type);

		}
	}catch(SQLException e) {
		e.printStackTrace();
		return null;
	}
		return game;
	}
	}


