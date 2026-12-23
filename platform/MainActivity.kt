package com.veveven.chacha_health

import android.app.Activity
import android.os.Build
import android.os.Bundle
import android.os.ext.SdkExtensions
import android.widget.TextView
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.request.AggregateRequest
import androidx.health.connect.client.time.TimeRangeFilter
import androidx.lifecycle.lifecycleScope
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import kotlinx.coroutines.launch

class MainActivity : FlutterFragmentActivity() {
    private var store: HabitStore? = null
    private var night: android.media.MediaPlayer? = null
    private var voice: android.media.MediaPlayer? = null
    private fun hush() { voice?.release(); voice = null }
    private fun silence() { hush(); night?.release(); night=null }
    private val calls = listOf(R.raw.woof_0_0, R.raw.woof_0_1, R.raw.woof_1_0,
        R.raw.woof_1_1, R.raw.woof_2_0, R.raw.woof_2_1)
    override fun onPause() { silence(); super.onPause() }
    override fun onDestroy() { silence(); store?.close(); super.onDestroy() }
    private val permission = HealthPermission.getReadPermission(StepsRecord::class)
    private var pending: MethodChannel.Result? = null
    private val request = registerForActivityResult(
        PermissionController.createRequestPermissionResultContract()
    ) { granted ->
        val reply = pending
        pending = null
        reply?.success(if (permission in granted) "ok" else "denied")
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger,"chacha/voice")
            .setMethodCallHandler { call, reply ->
                hush()
                val id = calls.getOrNull(call.arguments as? Int ?: -1)
                if (call.method == "play" && id != null && night == null &&
                    hasWindowFocus() && !isFinishing) {
                    runCatching {
                        voice = android.media.MediaPlayer.create(this, id)
                        voice?.apply {
                            setVolume(0.42f,0.42f)
                            setOnCompletionListener { if (voice === it) hush() }
                            setOnErrorListener { player, _, _ -> if (voice === player) hush(); true }
                            start()
                        }
                    }.onFailure { hush() }
                }
                reply.success(null)
            }
        MethodChannel(engine.dartExecutor.binaryMessenger,"chacha/night")
            .setMethodCallHandler { call, reply ->
                silence()
                if (call.method == "start" && !isFinishing && hasWindowFocus()) {
                    night = android.media.MediaPlayer.create(this, R.raw.night)?.apply {
                        setVolume(0.45f,0.45f)
                        setOnCompletionListener { silence() }
                        start()
                    }
                }
                reply.success(null)
            }
        store = HabitStore(this,engine.dartExecutor.binaryMessenger)
        MethodChannel(engine.dartExecutor.binaryMessenger, "chacha/steps")
            .setMethodCallHandler { call, reply ->
                if (call.method != "enable" && call.method != "read") {
                    reply.notImplemented()
                    return@setMethodCallHandler
                }
                if (Build.VERSION.SDK_INT < 34 || SdkExtensions.getExtensionVersion(34) < 20) {
                    reply.success("unsupported")
                    return@setMethodCallHandler
                }
                lifecycleScope.launch {
                    try {
                        if (HealthConnectClient.getSdkStatus(applicationContext) != HealthConnectClient.SDK_AVAILABLE) {
                            reply.success("unsupported")
                            return@launch
                        }
                        val client = HealthConnectClient.getOrCreate(applicationContext)
                        if (permission !in client.permissionController.getGrantedPermissions()) {
                            if (call.method == "enable" && pending == null) {
                                pending = reply
                                request.launch(setOf(permission))
                            } else reply.success("denied")
                            return@launch
                        }
                        if (call.method == "enable") {
                            reply.success("ok")
                            return@launch
                        }
                        val zone = ZoneId.systemDefault()
                        val now = Instant.now()
                        val today = now.atZone(zone).toLocalDate()
                        val totals = mutableMapOf<String,Long>()
                        val dates = call.argument<List<String>>("dates").orEmpty()
                        for (key in dates.distinct().take(8)) {
                            val day = LocalDate.parse(key)
                            if (day > today || day < today.minusDays(7)) continue
                            val start = day.atStartOfDay(zone).toInstant()
                            val end = if (day == today) now else day.plusDays(1).atStartOfDay(zone).toInstant()
                            if (end <= start) continue
                            val value = client.aggregate(AggregateRequest(
                                metrics = setOf(StepsRecord.COUNT_TOTAL),
                                timeRangeFilter = TimeRangeFilter.between(start, end)
                            ))[StepsRecord.COUNT_TOTAL]
                            if (value != null) totals[key] = value
                        }
                        reply.success(totals)
                    } catch (e: Exception) {
                        if (pending === reply) pending = null
                        reply.success(if (e is SecurityException) "denied" else "error")
                    }
                }
            }
    }
}

class StepsPrivacyActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(TextView(this).apply {
            setPadding(48, 80, 48, 48)
            textSize = 17f
            text = "茶々と歩数の取り扱い\n\n許可した場合のみヘルスコネクトから歩数を読み取り、日別の表示・目標の進捗・茶々の散歩と冒険に使います。歩数を端末内に保存し、外部送信や広告には使用しません。位置情報は取得しません。\n\nアプリの設定で自動取得を停止し、取得した歩数を削除できます。権限の取り消しはヘルスコネクトのアプリの権限から行えます。"
        })
    }
}
