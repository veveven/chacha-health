# Chacha Health 1.0.0 RC2
公開操作は行いません。更新時には versionCode を28より大きくし、配信用IDと署名の継続性を守ります。

## 配布物
- Chacha-Health-preview は検証用。com.veveven.chacha_health.rc102、arm64、管理者モードとサンプル広告あり。実行ごとに署名が変わるため、消去前にバックアップと復元の確認が必要です。0.15以前の別IDからは自動移行できません。
- Chacha-Play-unsigned は com.veveven.chacha_health、API 36。検証機能を無効にし広告SDKを外した署名前の配布候補です。広告視聴特典は無料。Play課金は残ります。公開鍵と秘密鍵の取り違えを防ぐため、署名は所有者が管理する端末で行います。
- Chacha-store に日本語説明、アイコン、フィーチャー画像、架空の記録による画面例を収録。掲載前に端末表示と照合してください。

## 初回配布の順序
1. Play Consoleで登録名・サポートメール・公開国・IDとアカウント種別を確認。プライバシーポリシーを運営者名、連絡先、実際の配信機能と照合し、ログイン不要の公開URLを設定。リポジトリの PRIVACY.md は原稿です。
2. Play App Signing を設定。既存のアップロード鍵がある場合はその鍵を使います。初回に新規作成する場合のみ JDK の keytool -genkeypair -keystore chacha-upload.p12 -storetype PKCS12 -alias upload -keyalg RSA -keysize 3072 -validity 10000 を使い、鍵とパスワードは別々に安全に保管します。秘密鍵やパスワードをGitに入れないでください。
3. 署名対象のコミットとAABの整合性を確認後、JDKのある端末で次を実行し、証明書をConsoleの登録情報と照合します。
```bash
UPLOAD_STORE="$HOME/chacha-upload.p12" UPLOAD_ALIAS=upload bash platform/sign-play.sh ChachaHealth-100rc2.aab
```
4. アプリのコンテンツで健康アプリ、データセーフティ、対象年齢、広告有無、コンテンツレーティング、アプリへのアクセスを申告。歩数読み取りの用途は目標の進捗・散歩・冒険。Health Connectの申告とアプリの権限を一致させます。映像と音の怖い演出、ペットのお別れも対象に含めます。アプリ内の共有コード、外部保存、ひとこと取得先、課金SDKの通信を確認します。
5. chacha_premium（非消費型）と chacha_monthly の月額基本プランを設定。月480円は案です。内部テストで購入・保留・失敗・解約・期限切れ・返金・復元を確認。端末側の照会のみで、サーバー側の購入検証は未導入です。
6. 署名した内部テスト版で、初回起動・アップデート・バックアップの別端末復元・コード誤り・破損・中止・CSV・全削除を架空記録で確認。全削除では保存済みファイル、Google Play契約とヘルスコネクト原本は残ります。歩数許可の拒否・取消、オフライン、フォント拡大、演出オフと途中離脱を確認します。端末の16KBページ環境、Play事前公開レポート、栄養表示と調理手順の専門家確認も推奨します。
7. Play Consoleに表示されるクローズドテスト条件を満たし、フィードバックを反映後に製品版アクセスを申請します。

## 根拠と制約
- https://developer.android.com/studio/publish/app-signing
- https://support.google.com/googleplay/android-developer/answer/14151465?hl=ja
- https://www.mext.go.jp/a_menu/syokuhinseibun/mext_00001.html
- https://fooddb.mext.go.jp/
- 栄養は食品成分データベースの代表食品を選び加工。加熱の歩留まり、油の残り、商品の差などは含みません。日合計は1人分で間食も含み、未確定の食事があれば非表示です。食事制限や治療中の方への処方ではありません。

## RC2
ホームの茶々の下にごはんとおやつを配置。おやつは種類の選択と入手を同じシートで行い、シートを閉じてから食事を開始します。体重と目標はホームと初期設定から同じ入力画面を使います。過去の体重を参照しただけでは今日の記録は増えません。身長と年齢・性別の入力は「記録スタイルとプロフィールを変更」に統合しました。RC1からは設定の記録の管理でバックアップし、RC2に復元できます。
