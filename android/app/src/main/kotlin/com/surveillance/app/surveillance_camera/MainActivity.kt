package com.surveillance.app.surveillance_camera

import android.content.Intent
import android.net.Uri
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.surveillance.app/filemanager"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "openFolder") {
                    val path = call.argument<String>("path") ?: ""
                    openFolder(path)
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun openFolder(path: String) {
        val dir = File(path)
        if (!dir.exists()) dir.mkdirs()

        try {
            // Try to open with a file manager using the document URI
            val uri = Uri.parse("content://com.android.externalstorage.documents/document/primary:Documents%2FSurveillanceCamera")
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "vnd.android.document/directory")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(intent)
        } catch (e: Exception) {
            try {
                // Fallback: open any file manager
                val intent = Intent(Intent.ACTION_VIEW).apply {
                    setDataAndType(Uri.parse("file://$path"), "*/*")
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(intent)
            } catch (e2: Exception) {
                try {
                    // Last fallback: open the default file manager app
                    val intent = Intent("android.intent.action.VIEW_DOWNLOADS").apply {
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    startActivity(intent)
                } catch (e3: Exception) {
                    // Give up silently
                }
            }
        }
    }
}
