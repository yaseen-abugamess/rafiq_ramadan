package com.sadaqah.rafiq_ramadan

import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val context = applicationContext
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "rafiq/adhan").setMethodCallHandler { call, result ->
            when (call.method) {
                "schedule" -> {
                    AdhanSchedule.save(context, call.arguments as String)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
