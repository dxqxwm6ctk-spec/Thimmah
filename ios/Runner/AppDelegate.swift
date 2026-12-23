import AppIntents
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // جسر «رسائل الدفع» — نفس اسم القناة على Android.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ThimmahPaymentCapture") {
      let channel = FlutterMethodChannel(name: "thimmah/payment_capture", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "access":
          if #available(iOS 16.0, *) { result("shortcuts") } else { result("unsupported") }
        case "drain":
          result(PaymentCaptureStore.drain())
        case "openAccessSettings":
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }
}

// MARK: - رسائل الدفع (iPhone)
//
// iOS ما بيسمح لأي تطبيق يقرأ الرسائل. البديل الرسمي: المستخدم بيعمل أتمتة
// بتطبيق «الاختصارات» (رسالة بتحتوي على كلمة معيّنة ← «سجّل رسالة دفع»)،
// والـIntent هون بيخزّن النص محلياً لحد ما Dart يسحبه عند فتح التطبيق.
// ما في أي إرسال للشبكة.

enum PaymentCaptureStore {
  private static let key = "thimmah.paymentCapture.pending"
  private static let maxPending = 50

  static func add(text: String, sender: String?) {
    let defaults = UserDefaults.standard
    var pending = defaults.array(forKey: key) as? [[String: Any]] ?? []
    var item: [String: Any] = [
      "text": text,
      "receivedAt": Int64(Date().timeIntervalSince1970 * 1000),
    ]
    if let sender, !sender.isEmpty { item["sender"] = sender }
    pending.append(item)
    if pending.count > maxPending { pending.removeFirst(pending.count - maxPending) }
    defaults.set(pending, forKey: key)
  }

  static func drain() -> [[String: Any]] {
    let defaults = UserDefaults.standard
    let pending = defaults.array(forKey: key) as? [[String: Any]] ?? []
    defaults.removeObject(forKey: key)
    return pending
  }
}

@available(iOS 16.0, *)
struct RecordPaymentMessageIntent: AppIntent {
  static var title: LocalizedStringResource = "سجّل رسالة دفع"
  static var description = IntentDescription("يرسل نص رسالة البنك لذمّتي لتظهر بصندوق «رسائل الدفع» وتأكّدها.")
  static var openAppWhenRun: Bool = false

  @Parameter(title: "الرسالة")
  var message: String

  @Parameter(title: "المرسل")
  var sender: String?

  static var parameterSummary: some ParameterSummary {
    Summary("سجّل \(\.$message) في ذمّتي")
  }

  func perform() async throws -> some IntentResult {
    let text = message.trimmingCharacters(in: .whitespacesAndNewlines)
    if !text.isEmpty { PaymentCaptureStore.add(text: text, sender: sender) }
    return .result()
  }
}

/// عملية Apple Pay من أتمتة «المعاملة» بتطبيق الاختصارات (iOS 17+): الأتمتة
/// بتعطي المبلغ والتاجر مباشرة، فمنبني منهم نص بيفهمه نفس محلّل الرسائل
/// بـDart ("purchase … amount … at …") بدل مسار تحليل منفصل.
@available(iOS 16.0, *)
struct RecordApplePayIntent: AppIntent {
  static var title: LocalizedStringResource = "سجّل عملية Apple Pay"
  // آبل بترفض الرفع (ITMS-90626) لو وصف الـIntent فيه كلمة "apple".
  static var description = IntentDescription("يرسل مبلغ وتاجر عملية الدفع من المحفظة لذمّتي لتظهر بصندوق «رسائل الدفع».")
  static var openAppWhenRun: Bool = false

  @Parameter(title: "المبلغ")
  var amount: String

  @Parameter(title: "التاجر")
  var merchant: String?

  @Parameter(title: "البطاقة")
  var card: String?

  static var parameterSummary: some ParameterSummary {
    Summary("سجّل \(\.$amount) لدى \(\.$merchant)")
  }

  func perform() async throws -> some IntentResult {
    let value = amount.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !value.isEmpty else { return .result() }
    var text = "Apple Pay purchase amount \(value)"
    if let merchant, !merchant.isEmpty { text += " at \(merchant)" }
    PaymentCaptureStore.add(text: text, sender: card.flatMap { $0.isEmpty ? nil : "Apple Pay · \($0)" } ?? "Apple Pay")
    return .result()
  }
}

@available(iOS 16.0, *)
struct ThimmahAppShortcuts: AppShortcutsProvider {
  @AppShortcutsBuilder
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: RecordPaymentMessageIntent(),
      phrases: ["سجّل رسالة دفع في \(.applicationName)", "Record payment message in \(.applicationName)"],
      shortTitle: "سجّل رسالة دفع",
      systemImageName: "creditcard"
    )
    AppShortcut(
      intent: RecordApplePayIntent(),
      phrases: ["سجّل عملية Apple Pay في \(.applicationName)", "Record Apple Pay purchase in \(.applicationName)"],
      shortTitle: "عملية Apple Pay",
      systemImageName: "wallet.pass"
    )
  }
}
