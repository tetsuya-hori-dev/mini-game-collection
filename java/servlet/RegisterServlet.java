package servlet;

import java.io.IOException;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.UsersDAO;
import model.RegisterLogic;
import model.User;
/**
 * Servlet implementation class RegisterServlet
 */
@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 新規登録画面へフォワード
        request.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(request, response);
    }
	/**
	 * @see HttpServlet#doPost(HttpServletRequest request, HttpServletResponse response)
	 */
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		request.setCharacterEncoding("UTF-8");
		//ユーザー情報の新規入力
	    String user_name = request.getParameter("user_name");
	    String password = request.getParameter("password");
	    String icon_id = request.getParameter("icon_id");
	    
	    //入力値を画面に戻すためにリクエストスコープにセット
	    request.setAttribute("user_name", user_name);
	    request.setAttribute("icon_id", icon_id);

	    //新規ユーザーの登録と判定
	    boolean hasError = false;
	    if (user_name == null||user_name.isEmpty()) {
	      request.setAttribute("userNameError", "ユーザー名を入力してください。");
	      hasError = true;
	    } else if (user_name.length() > 100) {
	      request.setAttribute("userNameError", "ユーザー名は100文字以内で入力してください。");
	      hasError = true;
	    }
	    if (password == null || password.isEmpty()) {
	      request.setAttribute("passwordError", "パスワードを入力してください。");
	      hasError = true;
	    } else if (password.length() > 10) {
	      request.setAttribute("passwordError", "パスワードは10文字以内で入力してください。");
	      hasError = true;
	    }
	    //もしエラーだったら新規登録画面へフォワード
	    if (hasError) {
	      request.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(request, response);
	      return;
	    }

	    try {
	    	//icon_idの末尾から.pngを切り落として保存
	    	String saveIconId = icon_id;
	        if (icon_id != null && icon_id.endsWith(".png")) {
	            saveIconId = icon_id.substring(0, icon_id.length() - 4); // ".png" の4文字分を削る
	        }

	    	//Userオブジェクトを一つにまとめる
            User user = new User(0,user_name, password, saveIconId);
	    	
            //指定されたユーザーが存在するのか確認
            RegisterLogic logic = new RegisterLogic();
            boolean isSuccess = logic.execute(user);
	      
            if (!isSuccess) {
            	request.setAttribute("userNameError", "既に存在するユーザーネームです。");
            	request.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(request, response);
            	return;
            }
            // 自動採番された USER_ID を持つユーザー情報をDBから再取得する
            UsersDAO dao = new UsersDAO();
            User registeredUser = dao.findByUserName(user.getUserName());
          
            if (registeredUser == null) {
            	request.setAttribute("userNameError", "登録後のログイン処理に失敗しました。");
            	request.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(request, response);
            	return;
            }

            //  登録成功後、自動的にログイン状態にしメイン画面へリダイレクト
            HttpSession session = request.getSession();
            session.setAttribute("loginUser", registeredUser);
          	RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/jsp/main.jsp");
          	dispatcher.forward(request, response);
         
	    } catch (RuntimeException e) {
	    	e.printStackTrace();
	    	request.setAttribute("errorMessage", "ユーザー登録中にデータベースエラーが発生しました。");
	    	request.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(request, response);
	    	return;
	    }
	}
}