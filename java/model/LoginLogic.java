package model;

import dao.UsersDAO;

public class LoginLogic {
	 public User execute(String user_name, String password) {
	   //DAOを使ってデータベースからユーザーを検索
	     UsersDAO dao = new UsersDAO();
	     User user = dao.findByUserName(user_name);
	   
	   //ユーザーが存在しない、またはパスワードが違えばfalse
	     if (user == null || !user.getPassword().equals(password)) {
		     return null;
	     }
	     
		//一致していればtrue
	      return user;
      }        
}
