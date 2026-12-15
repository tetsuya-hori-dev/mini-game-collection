package servlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import model.CPUPlayer;
import model.LiarsDice;


/**
 * ライアーズダイスを管理するServlet
 *
 * 主な役割
 *
 * 1. メニュー画面の表示
 * 2. ゲーム開始
 * 3. ゲーム画面の表示
 * 4. プレイヤーの宣言（bid）
 * 5. ダウト（challenge）
 * 6. CPUの行動処理
 */
@WebServlet("/LiarsDiceServlet")
public class LiarsDiceServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;


    /**
     * GET処理
     *
     * action=play
     *      → ゲーム画面を表示
     *
     * actionなし
     *      → ライアーズダイスのメニュー画面を表示
     */
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {


        // URLからactionを取得
        String action =
                request.getParameter("action");


        // ========================================
        // ゲーム画面を表示
        // ========================================
        if ("play".equals(action)) {


            // セッションを取得
            HttpSession session =
                    request.getSession();


            /*
             * 前回の処理で表示した
             * エラーメッセージなどを削除する。
             *
             * forward()より前に行う。
             */
            session.removeAttribute(
                    "errorMessage"
            );

            session.removeAttribute(
                    "resultMessage"
            );

            session.removeAttribute(
                    "cpuActionLogs"
            );


            // ゲーム画面へ移動
            request
                .getRequestDispatcher(
                    "/WEB-INF/jsp/liarsDice_play.jsp"
                )
                .forward(
                    request,
                    response
                );


            return;
        }


        // ========================================
        // actionが指定されていない場合
        //
        // ライアーズダイスの
        // ゲーム設定メニューを表示する
        // ========================================
        request
            .getRequestDispatcher(
                "/WEB-INF/jsp/liarsDice_menu.jsp"
            )
            .forward(
                request,
                response
            );
    }


    /**
     * POST処理
     *
     * start
     *      → ゲーム開始
     *
     * bid
     *      → 宣言
     *
     * challenge
     *      → ダウト
     */
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {


        // 日本語文字化け対策
        request.setCharacterEncoding("UTF-8");


        // actionを取得
        String action =
                request.getParameter("action");


        // セッションを取得
        HttpSession session =
                request.getSession();


        // ========================================
        // ゲーム開始
        // ========================================
        if ("start".equals(action)) {


            // 新しいライアーズダイスゲームを作成
            LiarsDice game =
                    new LiarsDice();


            /*
             * CPU人数
             *
             * 正しく取得できなかった場合は
             * デフォルトで2人
             */
            int cpuCount = 2;


            try {

                cpuCount =
                        Integer.parseInt(
                            request.getParameter(
                                "cpuCount"
                            )
                        );

            } catch (NumberFormatException e) {

                // 数値として取得できなかった場合は
                // デフォルト値の2人を使用する
            }


            // ========================================
            // プレイヤー一覧を作成
            // ========================================
            List<String> players =
                    new ArrayList<>();


            // 人間プレイヤー
            players.add("noob");


            // CPUを追加
            for (
                int i = 1;
                i <= cpuCount;
                i++
            ) {

                players.add(
                    "CPU" + i
                );
            }


            // ========================================
            // 最初のダイスを振る
            // ========================================
            game.roll(players);


            // ========================================
            // ゲーム情報をセッションに保存
            // ========================================
            session.setAttribute(
                    "liarsDiceGame",
                    game
            );


            // ========================================
            // ゲーム画面へ移動
            // ========================================
            response.sendRedirect(
                    request.getContextPath()
                    + "/LiarsDiceServlet?action=play"
            );


            return;
        }


        // ========================================
        // セッションからゲームを取得
        // ========================================
        LiarsDice game =
                (LiarsDice)
                session.getAttribute(
                    "liarsDiceGame"
                );


        // ========================================
        // ゲーム情報が存在しない場合
        //
        // メニュー画面へ戻す
        // ========================================
        if (game == null) {


            response.sendRedirect(
                    request.getContextPath()
                    + "/LiarsDiceServlet"
            );


            return;
        }


        // ========================================
        // 宣言
        // ========================================
        if ("bid".equals(action)) {


            try {


                // 宣言する個数
                int count =
                        Integer.parseInt(
                            request.getParameter(
                                "count"
                            )
                        );


                // 宣言する出目
                int value =
                        Integer.parseInt(
                            request.getParameter(
                                "value"
                            )
                        );


                // 現在のプレイヤーを取得
                String currentUser =
                        game.getCurrentTurnUser();


                // 宣言処理
                boolean isValid =
                        game.bid(
                            currentUser,
                            count,
                            value
                        );


                // 宣言がルール違反の場合
                if (!isValid) {


                    session.setAttribute(
                        "errorMessage",
                        "ルール違反です。"
                        + "個数を増やすか、"
                        + "同じ個数で出目を"
                        + "大きくしてください。"
                    );
                }


            } catch (NumberFormatException e) {


                session.setAttribute(
                    "errorMessage",
                    "数値を正しく入力してください。"
                );
            }


        // ========================================
        // ダウト
        // ========================================
        } else if ("challenge".equals(action)) {


            // 現在のプレイヤー
            String currentUser =
                    game.getCurrentTurnUser();


            // ダウト処理
            String resultMessage =
                    game.challenge(
                        currentUser
                    );


            // 結果をセッションに保存
            session.setAttribute(
                    "resultMessage",
                    resultMessage
            );


            // ========================================
            // ゲームが終了していなければ
            // 次のラウンドのダイスを振る
            // ========================================
            if (!game.isFinished()) {

                game.roll();
            }
        }


        // ========================================
        // CPUの行動ログ
        // ========================================
        List<String> cpuActionLogs =
                new ArrayList<>();


        /*
         * プレイヤー側でエラーが発生していない場合のみ
         * CPUのターンを進める
         */
        if (
            session.getAttribute(
                "errorMessage"
            ) == null
        ) {


            // ========================================
            // CPUのターンが続く限り処理
            // ========================================
            while (
                !game.isFinished()
                &&
                game
                    .getCurrentTurnUser()
                    .startsWith("CPU")
            ) {


                // 現在のCPU名
                String currentCpuName =
                        game.getCurrentTurnUser();


                /*
                 * CPUPlayerを作成
                 *
                 * Player型を使わず、
                 * CPUPlayerとして直接扱う
                 */
                CPUPlayer cpu =
                        new CPUPlayer(
                            currentCpuName,
                            currentCpuName
                        );


                // CPUのターンを実行
                String log =
                        cpu.playTurn(game);


                // ログを追加
                cpuActionLogs.add(
                    log
                );


                /*
                 * CPUがダウトした場合、
                 * ゲームが終了していなければ
                 * 次のラウンドのダイスを振る
                 */
                if (
                    log.contains("ダウト")
                    &&
                    !game.isFinished()
                ) {

                    game.roll();
                }
            }
        }


        // ========================================
        // CPUログが存在する場合
        // セッションに保存
        // ========================================
        if (!cpuActionLogs.isEmpty()) {


            session.setAttribute(
                    "cpuActionLogs",
                    cpuActionLogs
            );
        }


        // ========================================
        // ゲーム画面を再表示
        // ========================================
        response.sendRedirect(
                request.getContextPath()
                + "/LiarsDiceServlet?action=play"
        );
    }
}