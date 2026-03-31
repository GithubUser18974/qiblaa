package com.onelinkwallet.qibla.audio

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.os.Build
import android.provider.Settings
import android.widget.Toast
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class AudioPlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private val PREFS_NAME = "audio_manager_prefs"
    private val KEY_PREV_MODE = "previous_ringer_mode"

    private fun showToast(message: String) {
        try {
            Toast.makeText(context, message, Toast.LENGTH_SHORT).show()
        } catch (e: Exception) {}
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "com.onelinkwallet.qibla/audio")
        channel.setMethodCallHandler(this)
        context = binding.applicationContext
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "setRingerMode" -> {
                val mode = call.argument<Int>("mode") ?: 2
                val success = setRingerMode(mode)
                result.success(success)
            }
            "getRingerMode" -> {
                result.success(getRingerMode())
            }
            "hasDndPermission" -> {
                result.success(hasDndPermission())
            }
            "openDndSettings" -> {
                openDndSettings()
                result.success(null)
            }
            "silenceDevice" -> {
                val success = silenceDevice()
                result.success(success)
            }
            "restoreRingerMode" -> {
                val success = restoreRingerMode()
                result.success(success)
            }
            else -> result.notImplemented()
        }
    }

    private fun getAudioManager(): AudioManager {
        return context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    }

    private fun setRingerMode(mode: Int): Boolean {
        return try {
            val am = getAudioManager()
            am.ringerMode = mode
            true
        } catch (e: SecurityException) {
            false
        }
    }

    private fun getRingerMode(): Int {
        return getAudioManager().ringerMode
    }

    private fun hasDndPermission(): Boolean {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            nm.isNotificationPolicyAccessGranted
        } else {
            true
        }
    }

    private fun openDndSettings() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val intent = Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            try {
                context.startActivity(intent)
            } catch (e: Exception) {
                val fallbackIntent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                fallbackIntent.data = android.net.Uri.parse("package:${context.packageName}")
                fallbackIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                context.startActivity(fallbackIntent)
            }
        }
    }

    private fun silenceDevice(): Boolean {
        return try {
            if (!hasDndPermission()) {
                showToast("DND Permission Required")
                return false
            }
            
            val am = getAudioManager()
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit().putInt(KEY_PREV_MODE, am.ringerMode).apply()
            
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_PRIORITY)
            }
            
            am.ringerMode = AudioManager.RINGER_MODE_SILENT
            showToast("Silence Mode: ON")
            true
        } catch (e: SecurityException) {
            showToast("Security Error: ${e.message}")
            false
        }
    }

    private fun restoreRingerMode(): Boolean {
        return try {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val prevMode = prefs.getInt(KEY_PREV_MODE, AudioManager.RINGER_MODE_NORMAL)
            
            val am = getAudioManager()
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_ALL)
            }
            
            am.ringerMode = prevMode
            showToast("Silence Mode: OFF")
            true
        } catch (e: SecurityException) {
            showToast("Security Error: ${e.message}")
            false
        }
    }
}
