import 'package:flutter/material.dart';

const privacyText='''Chacha Health　プライバシーポリシー
2026年12月26日版

記録と利用目的
入力した呼び名、年齢、性別、身長、体重、目標、歩数、睡眠、習慣、食事・運動の設定と茶々の記録を、端末内での履歴表示、献立・運動例の提案、茶々の育成に使います。健康データを販売したり、広告やターゲティングに利用したりしません。

ヘルスコネクト
許可した場合のみ歩数を読み、日別集計、目標の進捗、散歩と冒険に使います。位置情報は取得せず、ヘルスコネクトへの書き込みも行いません。設定で停止・取り込み分の削除ができます。アクセス権は端末のヘルスコネクトで取り消せます。

通信と共有
「ひとこと」の手動更新または設定で許可した自動更新ではGitHubに接続します。接続先にはIPアドレス等の通信情報が伝わります。健康記録や呼び名は送信しません。購入と復元にはGoogle Playの購入状況と商品情報を利用します。広告を有効にした確認版で広告を選ぶと、Googleの広告SDKがIPアドレス、端末識別子、広告の操作、診断情報等を扱う場合があります。

ジム連携の試用機能は、利用者が選んで渡した共有コードを介して情報を共有します。連携情報は端末の鍵で暗号化して保存します。共有先での管理にご注意ください。

保存期間と削除
記録はこのアプリ内で削除するか、アプリのデータを消去またはアンインストールするまで端末内に保存します。「設定」から全記録を削除できます。書き出した暗号化ファイルや平文のCSVは選んだ保存先（クラウドを含む）で別途管理・削除してください。共有済みの情報、ヘルスコネクトの原本、Google Playの購入履歴や契約は消えません。

お問い合わせ
Chacha Health 開発者（veveven）へのお問い合わせは配布元のサポート窓口、または https://github.com/veveven/chacha-health/issues へ。公開窓口には個人情報・健康記録・復元コードを書き込まないでください。''';
const medicalNote='本アプリは医療機器ではなく、疾患の診断・治療・予防を目的としません。健康上の判断は医師などの専門家にご相談ください。';
class PrivacyPage extends StatelessWidget{
  const PrivacyPage({super.key});
  @override
  Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('プライバシーと健康情報')),body:const SafeArea(child:SingleChildScrollView(padding:EdgeInsets.all(20),child:SelectableText('$medicalNote\n\n$privacyText',style:TextStyle(height:1.6)))));
}
