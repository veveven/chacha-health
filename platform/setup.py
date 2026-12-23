from pathlib import Path
import shutil

app = Path("android/app")
src = app / "src/main"
activity = src / "kotlin/com/veveven/chacha_health/MainActivity.kt"
assert activity.is_file()
shutil.copyfile("platform/MainActivity.kt", activity)
shutil.copyfile("platform/HabitStore.kt",activity.with_name("HabitStore.kt"))
gradle = app / "build.gradle.kts"
gradle.write_text(gradle.read_text().replace("minSdk = flutter.minSdkVersion", "minSdk = 26"))
assert "minSdk = 26" in gradle.read_text()
with gradle.open("a") as out:
    out.write('''
dependencies {
    implementation("com.android.billingclient:billing:8.0.0")
    implementation("androidx.health.connect:connect-client:1.1.0")
    implementation("androidx.lifecycle:lifecycle-runtime-ktx:2.8.7")
}
''')
manifest = src / "AndroidManifest.xml"
xml = manifest.read_text().replace("<application",'''<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.health.READ_STEPS" />
    <application''',1)
xml = xml.replace("</application>",'''    <activity android:name=".StepsPrivacyActivity" android:exported="true">
            <intent-filter>
                <action android:name="androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE" />
            </intent-filter>
        </activity>
        <activity-alias android:name=".ViewPermissionUsageActivity"
            android:exported="true" android:targetActivity=".StepsPrivacyActivity"
            android:permission="android.permission.START_VIEW_PERMISSION_USAGE">
            <intent-filter>
                <action android:name="android.intent.action.VIEW_PERMISSION_USAGE" />
                <category android:name="android.intent.category.HEALTH_PERMISSIONS" />
            </intent-filter>
        </activity-alias>
    </application>''')
manifest.write_text(xml)

raw=src/'res/raw'
raw.mkdir(parents=True,exist_ok=True)
for age in range(3):
    for excited in range(2):
        sound=Path(f'platform/woof_{age}_{excited}.ogg')
        shutil.copyfile(sound,raw/sound.name)
