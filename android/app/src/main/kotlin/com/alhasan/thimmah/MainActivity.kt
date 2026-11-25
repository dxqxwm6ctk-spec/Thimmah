package com.alhasan.thimmah

import android.content.ComponentName
import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity لا FlutterActivity: واجهات RevenueCat الجاهزة
// (Paywall وCustomer Center) بتنعرض كـDialogFragment، وهذا بيحتاج
// FragmentManager. مع FlutterActivity العادية بترمي:
//   PAYWALLS_MISSING_WRONG_ACTIVITY
// وما بينفتح الـPaywall إطلاقاً.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // جسر «رسائل الدفع» — انظر PaymentNotificationListener.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "thimmah/payment_capture").setMethodCallHandler { call, result ->
            when (call.method) {
                "access" -> result.success(if (isListenerEnabled()) "granted" else "notGranted")
                "openAccessSettings" -> {
                    startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                    result.success(null)
                }
                "drain" -> result.success(PaymentCaptureStore.drain(applicationContext))
                else -> result.notImplemented()
            }
        }
    }

    private fun isListenerEnabled(): Boolean {
        val enabled = Settings.Secure.getString(contentResolver, "enabled_notification_listeners") ?: return false
        val component = ComponentName(this, PaymentNotificationListener::class.java)
        return enabled.split(':').any { ComponentName.unflattenFromString(it) == component }
    }
}
