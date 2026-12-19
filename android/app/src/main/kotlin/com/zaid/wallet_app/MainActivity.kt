package com.zaid.wallet_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channel = "wallet_app/local_store"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel).setMethodCallHandler { call, result ->
            val key = call.argument<String>("key")
            if (key == null) {
                result.error("missing_key", "A storage key is required.", null)
                return@setMethodCallHandler
            }
            val preferences = getSharedPreferences("wallet_app", MODE_PRIVATE)
            when (call.method) {
                "read" -> result.success(preferences.getString(key, null))
                "write" -> {
                    preferences.edit().putString(key, call.argument<String>("value") ?: "").apply()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
