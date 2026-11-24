import Flutter
import UIKit
import UniformTypeIdentifiers
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, UIDocumentPickerDelegate {
  private var nativeChannel: FlutterMethodChannel?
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
    }
  }

  private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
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
