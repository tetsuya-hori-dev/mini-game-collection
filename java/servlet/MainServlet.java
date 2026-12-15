package servlet;

import java.io.IOException;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.User;


/**
 * メイン画面を管理するServlet
 */
@WebServlet("/MainServlet")
public class MainServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;


    /**
     * GETリクエストの処理
     */
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {


        // ========================================
        // セッションを取得
        // ========================================
        HttpSession session =
                request.getSession();


        // ========================================
        // ログインユーザーを取得
        // ========================================
        User loginUser =
                (User) session.getAttribute(
                        "loginUser"
                );

        /*
         * 現在はMainServlet内では
         * loginUserを直接使用していませんが、
         * 今後ログイン確認などに使用できます。
         */


        // ========================================
        // actionを取得
        // ========================================
        String action =
                request.getParameter(
                        "action"
                );
        //ルールブックへ
      	if ("rule".equals(action)) {
      		request.getRequestDispatcher("/WEB-INF/jsp/rule.jsp").forward(request, response);
      		return; // ここで処理を終わらせる
      	}

        // ========================================
        // ライアーズダイス専用
        // ルール画面へ移動
        // ========================================
        if ("liarsDiceRule".equals(action)) {


            request
                .getRequestDispatcher(
                    "/WEB-INF/jsp/liarsDice_rule.jsp"
                )
                .forward(
                    request,
                    response
                );


            return;
        }


        // ========================================
        // actionがない場合
        // メイン画面を表示
        // ========================================
        RequestDispatcher dispatcher =
                request.getRequestDispatcher(
                    "/WEB-INF/jsp/main.jsp"
                );


        dispatcher.forward(
                request,
                response
        );
    }
}