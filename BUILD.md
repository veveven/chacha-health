# Chacha Health 開発版

Android arm64 向けの試作。記録は端末内の SQLite に保存し、外部 AI や広告 SDK は使用しない。歩数と睡眠は手入力。茶々は16コマの画像を用いたアニメーション。スタンプは各日のチェック数の合計。

## ビルド

GitHub Actions の Android preview は Flutter 3.35.7 から Android 部分を生成し、静的解析とウィジェットテスト後に APK を作成する。成功時に Chacha-Health-preview を取得し、ZIP を展開する。

試用専用。Flutter のテンプレートのデバッグ署名を使うため、別の実行で作成した APK は上書きできないことがある。削除時にデータが消えるので本番の健康記録には使用しない。配布前に継続利用できる署名、機種変更、データ削除機能を整備する。

ローカルでは Flutter 3.35.7 で flutter pub get、flutter analyze、flutter test の順に実行する。Android ビルド時はワークフローの Prepare Android project も先に実行する。

0.2 のアプリ ID は com.veveven.chacha_health.preview02 です。初版とは別にインストールされ、記録は引き継がれません。初版を削除する必要はありません。
