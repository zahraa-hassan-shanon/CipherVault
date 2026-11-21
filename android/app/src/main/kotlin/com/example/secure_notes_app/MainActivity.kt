package com.example.secure_notes_app

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.WindowManager
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val CLIPBOARD_CHANNEL = "com.example.secure_notes/clipboard"
    private val handler = Handler(Looper.getMainLooper())
    private var clearRunnable: Runnable? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CLIPBOARD_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleClear" -> {
                    val seconds = call.argument<Int>("seconds") ?: 30
                    clearRunnable?.let { handler.removeCallbacks(it) }
                    clearRunnable = Runnable { clearSystemClipboard() }
                    handler.postDelayed(clearRunnable!!, seconds * 1000L)
                    result.success(true)
                }
                "clearNow" -> {
                    clearRunnable?.let { handler.removeCallbacks(it) }
                    clearSystemClipboard()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun clearSystemClipboard() {
        try {
            val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                clipboard.clearPrimaryClip()
            } else {
                clipboard.setPrimaryClip(ClipData.newPlainText("", ""))
            }
        } catch (_: Exception) {}
    }
}
