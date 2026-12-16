# 遊び大全Webアプリケーション（卒業制作・チーム開発）

職業訓練校の卒業制作としてチームで開発した、複数のミニゲームを遊べるWebアプリケーションです。
ソリティア、UNO、大富豪、ライアーズダイス、ブラックジャックなどのゲームと、ユーザー管理・スコア記録（ベストタイム等）をデータベースと連携して実装しました。

## 画面イメージ(共通画面・担当ゲーム画面)
<img width="636" height="523" alt="画像1" src="https://github.com/user-attachments/assets/e81fede5-4896-4426-a75d-b4b68233ab11" />
<img width="1054" height="604" alt="画像3" src="https://github.com/user-attachments/assets/3b440f03-13f8-467a-bef2-3571befc2f51" />
<img width="740" height="506" alt="画像4" src="https://github.com/user-attachments/assets/97c451aa-35c9-4de6-bca2-d7e1364a9e50" />
<img width="756" height="476" alt="画像5" src="https://github.com/user-attachments/assets/e608df3b-7d05-4e01-b840-5dc81f3167ae" />
<img width="1100" height="501" alt="画像6" src="https://github.com/user-attachments/assets/5b97ae7b-057f-4226-98e7-595716586e08" />
<img width="1020" height="585" alt="画像8" src="https://github.com/user-attachments/assets/ee714a3f-05d8-432a-ae62-51e4c1f37a10" />
<img width="978" height="558" alt="画像9" src="https://github.com/user-attachments/assets/608fc328-2558-4383-a70e-4376470877e6" />
<img width="1077" height="619" alt="画像11" src="https://github.com/user-attachments/assets/604327c8-e4ab-491b-aa19-179180749e90" />
<img width="1063" height="609" alt="画像13" src="https://github.com/user-attachments/assets/411b3e41-3000-4935-9bac-0eedd8593f0e" />


## 開発体制・担当範囲
- **開発体制：** チーム開発（5名 ※企画・要件定義時は6名 / 制作期間：約1か月半 ※企画・要件定義〜テストまで）
- **私の担当範囲：**
  - 全員で企画立案・要件定義書の作成
  - 全DAOクラスの実装（MySQLとのデータ取得・更新・登録処理）
  - ブラックジャックおよびソリティアに関わる全コードの実装（モデル・ロジック・サーブレット/JSP等）
  - 他メンバーが制作したゲームのテストおよびバグの洗い出し
  - 自作ゲームのテスト・バグ発見およびデバッグ対応

## 使用技術
- **バックエンド**：Java 21（Servlet / JSP / MVCモデル / DAOパターン）
- **データベース**：MySQL 8.4（JDBC）
- **フロントエンド**：HTML5 / CSS3 / JavaScript
- **開発環境・ツール**：Eclipse / Apache Tomcat

## データベース構成（テーブル設計）
- `users` テーブル（ユーザー管理）
  - `user_id`：ユーザーID（主キー・自動採番）
  - `user_name`：ユーザー名（一意制約）
  - `password`：パスワード
  - `icon_id`：アイコン識別子／画像パス
  - `created_at`：アカウント作成日時
- `games` テーブル（ゲームマスタ）
  - `game_id`：ゲームID（主キー、例：`solitaire`、`BlackJack` など）
  - `game_name`：ゲーム名（ソリティア、UNO、大富豪、ライアーズダイス、ブラックジャック）
  - `game_type`：ゲーム種別（`time_attack`、`multi_player` など）
- `solitaire_times` テーブル（ソリティアのベストタイム記録）
  - `solitaire_time_id`：レコードID（主キー・自動採番）
  - `user_id`：`users.user_id` を参照する外部キー
  - `game_id`：`games.game_id` を参照する外部キー
  - `best_time_seconds`：最速クリアタイム（秒数）
  - `updated_at`：更新日時
  - ユーザーごとに1レコードのみ保持する一意制約（`uk_user_game`）を設定

## 工夫した点・苦労した点
- **外部キー・一意制約を意識したデータ設計：** `users`・`games`・`solitaire_times` を関連づけ、1ユーザー1ゲームあたりのベストタイムが重複せず更新されるよう設計しました。
- **複数ゲーム・全DAOの連携とデバッグ：** ユーザーや記録を扱うDAOと、ブラックジャック・ソリティアのゲーム処理・JSP表示を整理して実装し、自作部分・他メンバー担当部分の双方でテストとデバッグを行って全体の動作安定性を高めました。
