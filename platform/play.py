"""Stage an unsigned, ad-free bundle in a disposable checkout only."""
from pathlib import Path
app=Path('android/app')
gradle=app/'build.gradle.kts'
s=gradle.read_text()
assert 'com.veveven.chacha_health.rc102' in s
assert 'signingConfigs.getByName("debug")' in s
s=s.replace('com.veveven.chacha_health.rc102','com.veveven.chacha_health')
s=s.replace('signingConfig = signingConfigs.getByName("debug")','signingConfig = null')
s=s.replace('targetSdk = flutter.targetSdkVersion','targetSdk = 36')
assert 'targetSdk = 36' in s and 'signingConfigs.getByName("debug")' not in s
gradle.write_text(s)
manifest=app/'src/main/AndroidManifest.xml'
manifest.write_text(''.join(line.replace('Chacha Health RC2','Chacha Health') for line in manifest.read_text().splitlines(True) if 'com.google.android.gms.ads.APPLICATION_ID' not in line))
pub=Path('pubspec.yaml')
pub.write_text(''.join(line for line in pub.read_text().splitlines(True) if 'google_mobile_ads' not in line))
Path('lib/ads.dart').write_text('Future<bool> watch() async => true;\n')
for file in ['lib/main.dart','lib/atelier.dart']:
    p=Path(file)
    text=p.read_text()
    for old,new in [
        ('テスト広告を見て1枠追加','無料で1枠追加'),('テスト広告を1回見て入手','無料で入手'),
        ('広告1回でずっと使える','無料でずっと使える'),('テスト広告を見て受け取る','無料で受け取る'),
        ('視聴完了','受け取り完了'),('広告を見る','受け取る'),('広告で6枠','追加で6枠'),
        ('・広告なし',''),('広告を見ずにおやつを受け取れます。',''),
        ('視聴 ${pet.n("half")} / 2 回で1個','無料で入手'),('広告1回で入手','無料で入手'),
        ("if(subscribed&&key=='bone')","if(key=='bone')"),('広告を読み込み中','準備中'),
        ('茶々プラス ・ 広告なし','茶々プラス'),('広告なしで受け取る','受け取る'),
        ('茶々プレミアム ・ 買い切り','茶々プレミアム ・ 買い切り'),
    ]: text=text.replace(old,new)
    p.write_text(text)
