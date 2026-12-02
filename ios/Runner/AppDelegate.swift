import Flutter
import UIKit
import UniformTypeIdentifiers
import UserNotifications
#if canImport(AppIntents)
import AppIntents
#endif

private extension Notification.Name {
  static let bankTrackerApplePayReceived = Notification.Name(
    "com.lucacossu.banktracker.applePayReceived"
  )
}

/// Thread-safe persistent queue for iOS Apple Pay Shortcuts App Intent events.
/// Stored inside the app's own UserDefaults container (works even with free sideloading,
/// requiring zero App Groups or paid entitlements).
private enum ApplePayShortcutQueue {
  private static let storageKey = "banktracker_ios_apple_pay_queue"
  private static let maxQueuedItems = 200
  private static let lock = NSLock()

  static func enqueue(
    amount: String,
    merchant: String,
    cardName: String?
  ) -> [String: Any] {
    let cleanAmount = amount.trimmingCharacters(in: .whitespacesAndNewlines)
    let cleanMerchant = merchant.trimmingCharacters(in: .whitespacesAndNewlines)
    let cleanCard = cardName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let displayMerchant = cleanMerchant.isEmpty ? "Apple Pay" : cleanMerchant

    var payload: [String: Any] = [
      "packageName": "com.apple.Passbook",
      "appName": "Apple Pay",
      "title": "Apple Pay",
      "body": "\(displayMerchant) · \(cleanAmount)",
      "timestamp": Int(Date().timeIntervalSince1970 * 1000),
      "structuredAmount": cleanAmount,
      "structuredMerchant": displayMerchant,
    ]
    if !cleanCard.isEmpty {
      payload["cardName"] = cleanCard
    }

    lock.lock()
    var list = loadLocked()
    list.append(payload)
    if list.count > maxQueuedItems {
      list = Array(list.suffix(maxQueuedItems))
    }
    saveLocked(list)
    lock.unlock()

    DispatchQueue.main.async {
      NotificationCenter.default.post(
        name: .bankTrackerApplePayReceived,
        object: payload
      )
    }

    return payload
  }

  static func drainAll() -> [[String: Any]] {
    lock.lock()
    let list = loadLocked()
    UserDefaults.standard.removeObject(forKey: storageKey)
    lock.unlock()
    return list
  }

  private static func loadLocked() -> [[String: Any]] {
    guard
      let data = UserDefaults.standard.data(forKey: storageKey),
      let parsed = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]]
    else {
      return []
    }
    return parsed
  }

  private static func saveLocked(_ items: [[String: Any]]) {
    guard let data = try? JSONSerialization.data(withJSONObject: items) else {
      return
    }
    UserDefaults.standard.set(data, forKey: storageKey)
  }
}

#if canImport(AppIntents)
@available(iOS 16.0, *)
struct LogApplePayExpenseIntent: AppIntent {
  static var title: LocalizedStringResource = "Registra spesa Apple Pay"
  static var description = IntentDescription(
    "Salva in background un pagamento Apple Pay in BankTracker."
  )
  static var openAppWhenRun: Bool = false

  @Parameter(title: "Importo")
  var amount: String

  @Parameter(title: "Esercente")
  var merchant: String

  @Parameter(title: "Carta")
  var cardName: String?

  static var parameterSummary: some ParameterSummary {
    Summary("Registra \(\.$amount) presso \(\.$merchant)") {
      \.$cardName
    }
  }

  func perform() async throws -> some IntentResult {
    _ = ApplePayShortcutQueue.enqueue(
      amount: amount,
      merchant: merchant,
      cardName: cardName
    )
    return .result()
  }
}

@available(iOS 16.4, *)
struct BankTrackerAppShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: LogApplePayExpenseIntent(),
      phrases: [
        "Registra spesa Apple Pay in \(.applicationName)",
      ],
      shortTitle: "Registra spesa Apple Pay",
      systemImageName: "creditcard"
    )
  }
}
#endif

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, UIDocumentPickerDelegate, FlutterStreamHandler {
  private var nativeChannel: FlutterMethodChannel?
  private var notifEventChannel: FlutterEventChannel?
  private var notifEventSink: FlutterEventSink?
  private var applePayObserver: NSObjectProtocol?
  private var pendingResult: FlutterResult?
  private var pendingMode: String?
  private var pendingTempFileURL: URL?
  private var pendingSaveFileName: String?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BankTrackerNativeBridge") {
      let channel = FlutterMethodChannel(
        name: "com.lucacossu.banktracker/native",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { [weak self] call, result in
        self?.handleMethodCall(call, result: result)
      }
      self.nativeChannel = channel

      let eventChannel = FlutterEventChannel(
        name: "com.lucacossu.banktracker/notifications",
        binaryMessenger: registrar.messenger()
      )
      eventChannel.setStreamHandler(self)
      self.notifEventChannel = eventChannel
    }
  }

  func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    self.notifEventSink = events
    if let existing = applePayObserver {
      NotificationCenter.default.removeObserver(existing)
    }
    self.applePayObserver = NotificationCenter.default.addObserver(
      forName: .bankTrackerApplePayReceived,
      object: nil,
      queue: .main
    ) { [weak self] notification in
      if let payload = notification.object as? [String: Any] {
        self?.notifEventSink?(payload)
      }
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    if let existing = applePayObserver {
      NotificationCenter.default.removeObserver(existing)
      self.applePayObserver = nil
    }
    self.notifEventSink = nil
    return nil
  }

  private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "drainPendingNotifications":
      result(ApplePayShortcutQueue.drainAll())
    case "pickTextFile":
      DispatchQueue.main.async { [weak self] in
        self?.presentOpenPicker(result: result)
      }
    case "saveTextFile":
      let args = call.arguments as? [String: Any]
      let fileName = (args?["fileName"] as? String) ?? "BankTracker_Export.txt"
      let content = (args?["content"] as? String) ?? ""
      DispatchQueue.main.async { [weak self] in
        self?.presentSavePicker(fileName: fileName, content: content, result: result)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func activeViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
    let keyWindow = scenes
      .first(where: { $0.activationState == .foregroundActive })?
      .windows.first(where: { $0.isKeyWindow })
      ?? scenes.flatMap { $0.windows }.first(where: { $0.isKeyWindow })
      ?? scenes.flatMap { $0.windows }.first
    var top = keyWindow?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }

  private func resetPendingState() {
    if let tempURL = pendingTempFileURL {
      try? FileManager.default.removeItem(at: tempURL)
    }
    pendingResult = nil
    pendingMode = nil
    pendingTempFileURL = nil
    pendingSaveFileName = nil
  }

  private func presentOpenPicker(result: @escaping FlutterResult) {
    if let previous = pendingResult {
      previous(nil)
      resetPendingState()
    }
    guard let presenter = activeViewController() else {
      result(nil)
      return
    }

    pendingResult = result
    pendingMode = "pick"

    let contentTypes: [UTType] = [
      .commaSeparatedText,
      .json,
      .plainText,
      .utf8PlainText,
      .text,
      .data,
    ]
    let picker = UIDocumentPickerViewController(
      forOpeningContentTypes: contentTypes,
      asCopy: true
    )
    picker.allowsMultipleSelection = false
    picker.delegate = self
    presenter.present(picker, animated: true)
  }

  private func presentSavePicker(
    fileName: String,
    content: String,
    result: @escaping FlutterResult
  ) {
    if let previous = pendingResult {
      previous(nil)
      resetPendingState()
    }
    guard let presenter = activeViewController() else {
      result(nil)
      return
    }

    let safeName = (fileName as NSString).lastPathComponent
    let finalName = safeName.isEmpty ? "BankTracker_Export.txt" : safeName
    let tempURL = FileManager.default.temporaryDirectory
      .appendingPathComponent(finalName)

    do {
      try content.write(to: tempURL, atomically: true, encoding: .utf8)
    } catch {
      result(nil)
      return
    }

    pendingResult = result
    pendingMode = "save"
    pendingTempFileURL = tempURL
    pendingSaveFileName = finalName

    let picker = UIDocumentPickerViewController(
      forExporting: [tempURL],
      asCopy: true
    )
    picker.delegate = self
    presenter.present(picker, animated: true)
  }

  func documentPicker(
    _ controller: UIDocumentPickerViewController,
    didPickDocumentsAt urls: [URL]
  ) {
    let result = pendingResult
    let mode = pendingMode
    let savedName = pendingSaveFileName
    defer { resetPendingState() }

    guard let result = result else { return }

    if mode == "pick" {
      guard let url = urls.first else {
        result(nil)
        return
      }
      let accessed = url.startAccessingSecurityScopedResource()
      defer {
        if accessed {
          url.stopAccessingSecurityScopedResource()
        }
      }
      if let utf8Text = try? String(contentsOf: url, encoding: .utf8) {
        result(utf8Text)
      } else if let latin1Text = try? String(contentsOf: url, encoding: .isoLatin1) {
        result(latin1Text)
      } else {
        result(nil)
      }
    } else if mode == "save" {
      let exportedName = urls.first?.lastPathComponent ?? savedName ?? "File salvato"
      result(exportedName)
    } else {
      result(nil)
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    let result = pendingResult
    resetPendingState()
    result?(nil)
  }
}
