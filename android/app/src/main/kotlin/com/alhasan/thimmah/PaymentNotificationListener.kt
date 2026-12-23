package com.alhasan.thimmah

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Parcelable
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import org.json.JSONArray
import org.json.JSONObject

/**
 * يلتقط إشعارات تطبيقات الرسائل (SMS) اللي شكلها عملية بنكية، ويخزّن نصها
 * محلياً لحد ما Dart يسحبها (`PaymentCaptureStore.drain`) ويحلّلها.
 *
 * ليش إشعارات لا إذن READ_SMS: Google Play بيقيّد أذونات SMS بشدّة، وهاد
 * الإذن بيفعّله المستخدم بنفسه من الإعدادات وبيقدر يلغيه بأي وقت.
 *
 * الخصوصية: أي إشعار ما بيعدّي الفلتر (`looksLikePayment`) ما بينقرأ أبعد
 * من هالدالة وما بينحفظ أبداً. ما في أي إرسال للشبكة من هون.
 */
class PaymentNotificationListener : NotificationListenerService() {

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        val notification = sbn?.notification ?: return
        if (sbn.packageName == packageName) return
        // ميزة Pro: Dart بيكتب المفتاح حسب الاشتراك. بلاه ما منقرأ ولا إشعار.
        if (!captureFlag("enabled")) return
        if (notification.flags and Notification.FLAG_GROUP_SUMMARY != 0) return
        // تطبيقات البنوك والمحافظ: خيار يفعّله المستخدم من شاشة «رسائل الدفع».
        // نفس فلتر looksLikePayment تحت بيحدد شو بينحفظ، فالباقي بيتجاهل.
        if (!isMessagingSource(sbn.packageName, notification) && !bankAppsEnabled()) return
        if (notification.flags and Notification.FLAG_ONGOING_EVENT != 0) return

        val extras = notification.extras ?: return
        val sender = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()
        val text = latestMessageText(notification) ?: return
        if (!looksLikePayment(text)) return

        if (PaymentCaptureStore.add(applicationContext, text, sender, sbn.postTime)) {
            showCaptureNotification(applicationContext)
        }
    }

    /** مفتاح shared_preferences تبع Flutter (بادئة «flutter.» بملف FlutterSharedPreferences). */
    private fun captureFlag(name: String): Boolean =
        applicationContext.getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
            .getBoolean("flutter.payment_capture.$name", false)

    private fun bankAppsEnabled(): Boolean = captureFlag("bank_apps")

    private fun isMessagingSource(pkg: String, notification: Notification): Boolean =
        notification.category == Notification.CATEGORY_MESSAGE || MESSAGING_PACKAGES.contains(pkg)

    /** بإشعارات MessagingStyle آخر رسالة بالمحادثة هي الجديدة؛ غير هيك النص الكامل. */
    private fun latestMessageText(notification: Notification): String? {
        val extras = notification.extras
        @Suppress("DEPRECATION")
        val messages: Array<Parcelable>? = extras.getParcelableArray(Notification.EXTRA_MESSAGES)
        if (!messages.isNullOrEmpty()) {
            val last = messages.last()
            if (last is android.os.Bundle) {
                last.getCharSequence("text")?.toString()?.takeIf { it.isNotBlank() }?.let { return it }
            }
        }
        val big = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString()
        if (!big.isNullOrBlank()) return big
        return extras.getCharSequence(Notification.EXTRA_TEXT)?.toString()?.takeIf { it.isNotBlank() }
    }

    companion object {
        private const val CHANNEL_ID = "thimmah_payment_capture"
        private const val NOTIFICATION_ID = NOTIFICATION_ID_PUBLIC

        private val MESSAGING_PACKAGES = setOf(
            "com.google.android.apps.messaging",
            "com.samsung.android.messaging",
            "com.android.mms",
            "com.android.messaging",
            "com.huawei.message",
            "com.miui.mms",
            "com.oneplus.mms",
            "com.coloros.mms",
            "com.motorola.messaging",
            "com.textra",
            "com.truecaller",
        )

        private val ARABIC_DIGIT = Regex("[٠-٩]")
        private val DIGIT = Regex("\\d")
        private val PAYMENT_WORDS = Regex(
            "شراء|مشتريات|خصم|سحب|دفع|مدفوع|مدين|تسديد|سداد|حوالة|تحويل|إيداع|ايداع|دائن|استرداد|راتب|فاتور|" +
                "debit|credit|purchase|spent|paid|payment|withdraw|deposit|refund|transfer|POS|bill",
            RegexOption.IGNORE_CASE,
        )
        private val OTP_WORDS = Regex(
            "\\bOTP\\b|one[- ]?time|verification code|رمز\\s*(ال)?تحقق|رمز\\s*(ال)?تفعيل|كلمة\\s*(ال)?مرور\\s*لمرة|رمز\\s*لمرة",
            RegexOption.IGNORE_CASE,
        )

        /** فلتر أولي سريع — التحليل الحقيقي بيصير بـDart (`parsePaymentMessage`). */
        fun looksLikePayment(text: String): Boolean {
            if (text.length > 1000) return false
            val hasDigit = DIGIT.containsMatchIn(text) || ARABIC_DIGIT.containsMatchIn(text)
            return hasDigit && PAYMENT_WORDS.containsMatchIn(text) && !OTP_WORDS.containsMatchIn(text)
        }

        fun showCaptureNotification(context: Context) {
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                manager.createNotificationChannel(
                    NotificationChannel(CHANNEL_ID, context.getString(R.string.payment_capture_channel), NotificationManager.IMPORTANCE_DEFAULT).apply {
                        description = context.getString(R.string.payment_capture_channel_description)
                    },
                )
            }
            // نفس مخطّط thimmah://app المسجّل بالـManifest — go_router بيفتح /captures.
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse("thimmah://app/captures")).apply {
                setPackage(context.packageName)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            }
            val pending = PendingIntent.getActivity(
                context, NOTIFICATION_ID, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val count = PaymentCaptureStore.count(context)
            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(context, CHANNEL_ID)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context)
            }
            val notification = builder
                .setSmallIcon(R.mipmap.ic_launcher)
                .setContentTitle(context.getString(R.string.payment_capture_title))
                .setContentText(if (count > 1) context.getString(R.string.payment_capture_body_many, count) else context.getString(R.string.payment_capture_body_single))
                .setContentIntent(pending)
                .setAutoCancel(true)
                .build()
            try {
                manager.notify(NOTIFICATION_ID, notification)
            } catch (_: SecurityException) {
                // إذن الإشعارات مرفوض — الرسالة محفوظة وبتظهر لما يفتح التطبيق.
            }
        }
    }
}

const val NOTIFICATION_ID_PUBLIC = 7301

/** تخزين مؤقت للرسائل الملتقطة لحد ما Dart يسحبها. */
object PaymentCaptureStore {
    private const val PREFS = "thimmah_payment_capture"
    private const val KEY_PENDING = "pending"
    private const val KEY_RECENT = "recent_hashes"
    private const val MAX_PENDING = 50
    private const val MAX_RECENT = 100

    @Synchronized
    fun add(context: Context, text: String, sender: String?, postedAt: Long): Boolean {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        // نفس الإشعار بينعاد نشره (تحديث، قراءة، تجميع) — منتجاهل المكرّر.
        val hash = text.trim().replace(Regex("\\s+"), " ").hashCode().toString()
        val recent = prefs.getString(KEY_RECENT, "")!!.split(',').filter { it.isNotEmpty() }
        if (recent.contains(hash)) return false

        val pending = JSONArray(prefs.getString(KEY_PENDING, "[]"))
        pending.put(JSONObject().put("text", text).put("sender", sender ?: JSONObject.NULL).put("receivedAt", postedAt))
        val trimmed = JSONArray()
        val start = maxOf(0, pending.length() - MAX_PENDING)
        for (i in start until pending.length()) trimmed.put(pending.get(i))

        prefs.edit()
            .putString(KEY_PENDING, trimmed.toString())
            .putString(KEY_RECENT, (recent + hash).takeLast(MAX_RECENT).joinToString(","))
            .apply()
        return true
    }

    @Synchronized
    fun count(context: Context): Int =
        JSONArray(context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY_PENDING, "[]")).length()

    @Synchronized
    fun drain(context: Context): List<Map<String, Any?>> {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val pending = JSONArray(prefs.getString(KEY_PENDING, "[]"))
        prefs.edit().putString(KEY_PENDING, "[]").apply()
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.cancel(NOTIFICATION_ID_PUBLIC)
        return (0 until pending.length()).map { i ->
            val item = pending.getJSONObject(i)
            mapOf(
                "text" to item.optString("text"),
                "sender" to (if (item.isNull("sender")) null else item.optString("sender")),
                "receivedAt" to item.optLong("receivedAt"),
            )
        }
    }
}
