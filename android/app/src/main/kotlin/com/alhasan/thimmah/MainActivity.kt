package com.alhasan.thimmah

import io.flutter.embedding.android.FlutterFragmentActivity

// FlutterFragmentActivity لا FlutterActivity: واجهات RevenueCat الجاهزة
// (Paywall وCustomer Center) بتنعرض كـDialogFragment، وهذا بيحتاج
// FragmentManager. مع FlutterActivity العادية بترمي:
//   PAYWALLS_MISSING_WRONG_ACTIVITY
// وما بينفتح الـPaywall إطلاقاً.
class MainActivity : FlutterFragmentActivity()
