package servlet;

import java.io.IOException;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.LoginLogic;
import model.User;

/**
 * Servlet implementation class LoginServlet
 */
@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	/**
	 * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse response)
	 */
	//ログイン画面を表示する
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
	//jspへフォワード
	 RequestDispatcher dispatcher = request.getRequestDispatcher("/index.jsp");
	 dispatcher.forward(request, response);	
	}
	
	/**
	 * @see HttpServlet#doPost(HttpServletRequest request, HttpServletResponse response)
	 */
 
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		
	// リクエストパラメータの取得
     request.setCharacterEncoding("UTF-8");
	 String name = request.getParameter("user_name");
	 String pass = request.getParameter("password");
	 
	 //ログイン処理
	 LoginLogic loginLogic = new LoginLogic();
	 User loginUser = loginLogic.execute(name,pass);
	
	 //ログイン成功時の処理
	 if(loginUser != null) {
		
	  //ユーザー情報をセッションスコープに保存
	    HttpSession session = request.getSession();
	    session.setAttribute("loginUser",loginUser);

	    RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/jsp/main.jsp");
	    dispatcher.forward(request, response);

	 }else {
	  //ログイン失敗時、エラーメッセージをリクエストスコープに保存
		request.setAttribute("errorMessage", "ログインに失敗しました。");
	  //エラーメッセージをもったままindex.jspに移動する
		RequestDispatcher dispatcher = request.getRequestDispatcher("/index.jsp");
		dispatcher.forward(request, response);	
	 }
	}	
}