package com.changs.prototype.prototype

import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var ringing: Vibrator? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "prototype/call_vibration")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> startRinging()
                    "stop" -> stopRinging()
                    else -> return@setMethodCallHandler result.notImplemented()
                }
                result.success(null)
            }
    }

    @Suppress("DEPRECATION")
    private fun startRinging() {
        if (ringing != null || isFinishing || isDestroyed) return
        val motor = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            getSystemService(VibratorManager::class.java)?.defaultVibrator
        } else {
            getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        } ?: return
        if (!motor.hasVibrator()) return
        // 대기, 진동, 짧은 쉼, 진동, 긴 쉼 순서(ms). 두 번씩 묶어 반복한다.
        val rhythm = longArrayOf(0, 450, 180, 450, 1320)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            motor.vibrate(VibrationEffect.createWaveform(rhythm, 0))
        } else {
            motor.vibrate(rhythm, 0)
        }
        ringing = motor
    }

    private fun stopRinging() {
        ringing?.cancel()
        ringing = null
    }

    override fun onPause() {
        // Flutter 생명주기 메시지가 늦어지는 경우에도 진동을 남기지 않는다.
        stopRinging()
        super.onPause()
    }
}
