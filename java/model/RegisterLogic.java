package model;

import dao.UsersDAO;


/**
 * ユーザー登録処理を行うロジッククラス
 */
public class RegisterLogic {


    /**
     * ユーザー登録を実行する
     *
     * @param user 登録するユーザー情報
     * @return 登録成功ならtrue、失敗ならfalse
     */
    public boolean execute(User user) {


        // UsersDAOを生成
        UsersDAO dao = new UsersDAO();


        // ========================================
        // ユーザー名の重複チェック
        // ========================================
        //
        // 登録前に同じユーザー名が
        // すでに登録されていないか確認する
        //
        User registerUser =
                dao.findByUserName(
                        user.getUserName()
                );


        // ========================================
        // 同じユーザー名が存在する場合
        // 登録できないのでfalseを返す
        // ========================================
        if (registerUser != null) {

            return false;
        }


        // ========================================
        // データベースへユーザーを登録
        // ========================================
        //
        // UserオブジェクトをDAOへ渡し、
        // usersテーブルへINSERTする
        //
        boolean isInserted =
                dao.registerUser(user);


        // ========================================
        // 登録結果をそのまま返す
        //
        // 成功 → true
        // 失敗 → false
        // ========================================
        return isInserted;
    }
}