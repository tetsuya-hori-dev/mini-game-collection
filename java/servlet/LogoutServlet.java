package servlet;

import java.io.IOException;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

/**
 * Servlet implementation class logoutServlet
 */
@WebServlet("/LogoutServlet")
public class LogoutServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
	
			// セッションスコープを破棄
			HttpSession session = request.getSession();
			session.invalidate();
				
			//ログアウト画面へ
			RequestDispatcher dispatcher =request.getRequestDispatcher("/WEB-INF/jsp/logout.jsp");
				dispatcher.forward(request, response);
		}
	}