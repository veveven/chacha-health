package com.veveven.chacha_health

import androidx.activity.result.contract.ActivityResultContracts
import androidx.lifecycle.lifecycleScope
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.ByteArrayOutputStream

class Documents(private val activity: FlutterFragmentActivity) {
    private var pending: MethodChannel.Result? = null
    private var body: String? = null
    private val picker = activity.registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { event ->
        val result = pending ?: return@registerForActivityResult
        val content = body
        val uri = event.data?.data
        if (event.resultCode != android.app.Activity.RESULT_OK || uri == null) {
            pending = null
            body = null
            result.success(null)
            return@registerForActivityResult
        }
        activity.lifecycleScope.launch {
            try {
                val value: Any = withContext(Dispatchers.IO) {
                    val resolver = activity.contentResolver
                    if (content != null) {
                        checkNotNull(resolver.openOutputStream(uri,"wt")).use { it.write(content.toByteArray()) }
                        true
                    } else {
                        checkNotNull(resolver.openInputStream(uri)).use { stream ->
                            val buf = ByteArray(16384)
                            val out = ByteArrayOutputStream()
                            while (true) {
                                val count = stream.read(buf)
                                if (count < 0) break
                                require(out.size()+count <= 16*1024*1024)
                                out.write(buf,0,count)
                            }
                            out.toString("UTF-8")
                        }
                    }
                }
                result.success(value)
            } catch (_: Exception) { result.error("io","Document unavailable",null) }
            finally { pending=null; body=null }
        }
    }
    fun bind(channel: MethodChannel) {
        channel.setMethodCallHandler { call, result ->
            if (pending != null) { result.error("busy","Pending",null); return@setMethodCallHandler }
            if (call.method !in listOf("save","open")) { result.notImplemented(); return@setMethodCallHandler }
            val save = call.method=="save"
            val name = call.argument<String>("name")
            body = call.argument<String>("body")
            pending = result
            try {
                picker.launch(android.content.Intent(if(save) android.content.Intent.ACTION_CREATE_DOCUMENT else android.content.Intent.ACTION_OPEN_DOCUMENT).apply {
                    addCategory(android.content.Intent.CATEGORY_OPENABLE)
                    type = if(!save) "*/*" else if(name?.endsWith(".csv")==true) "text/csv" else "application/octet-stream"
                    if(save)putExtra(android.content.Intent.EXTRA_TITLE,name)
                })
            } catch (_: Exception) { pending=null; body=null; result.error("picker","Unavailable",null) }
        }
    }
}
