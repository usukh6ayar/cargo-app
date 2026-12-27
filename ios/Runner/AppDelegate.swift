import Flutter
import UIKit
import AVFoundation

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
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "CargoScanner") {
      FlutterMethodChannel(name: "cargo/barcode_scanner", binaryMessenger: registrar.messenger())
        .setMethodCallHandler { call, result in
          guard call.method == "scan" else { result(FlutterMethodNotImplemented); return }
          DispatchQueue.main.async {
            guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
              result(FlutterError(code: "NO_WINDOW", message: "Camera unavailable", details: nil))
              return
            }
            let scanner = CargoScannerViewController()
            scanner.onResult = { code in result(code) }
            root.present(scanner, animated: true)
          }
        }
    }
  }
}

final class CargoScannerViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
  var onResult: ((String?) -> Void)?
  private let session = AVCaptureSession()
  private var completed = false

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .black
    let cancel = UIButton(type: .system)
    cancel.setTitle("Болих", for: .normal)
    cancel.setTitleColor(.white, for: .normal)
    cancel.addTarget(self, action: #selector(cancelScan), for: .touchUpInside)
    cancel.frame = CGRect(x: 20, y: 55, width: 80, height: 44)
    view.addSubview(cancel)
    AVCaptureDevice.requestAccess(for: .video) { granted in
      DispatchQueue.main.async { granted ? self.startCamera() : self.finish(nil) }
    }
  }

  private func startCamera() {
    guard let device = AVCaptureDevice.default(for: .video),
          let input = try? AVCaptureDeviceInput(device: device),
          session.canAddInput(input) else { finish(nil); return }
    session.addInput(input)
    let output = AVCaptureMetadataOutput()
    guard session.canAddOutput(output) else { finish(nil); return }
    session.addOutput(output)
    output.setMetadataObjectsDelegate(self, queue: .main)
    output.metadataObjectTypes = [.qr, .ean8, .ean13, .code128, .code39, .code93, .upce, .pdf417, .dataMatrix]
    let preview = AVCaptureVideoPreviewLayer(session: session)
    preview.frame = view.bounds
    preview.videoGravity = .resizeAspectFill
    view.layer.insertSublayer(preview, at: 0)
    DispatchQueue.global(qos: .userInitiated).async { self.session.startRunning() }
  }

  func metadataOutput(_ output: AVCaptureMetadataOutput,
                      didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
    guard let code = (metadataObjects.first as? AVMetadataMachineReadableCodeObject)?.stringValue else { return }
    finish(code)
  }

  @objc private func cancelScan() { finish(nil) }

  private func finish(_ value: String?) {
    guard !completed else { return }
    completed = true
    onResult?(value)
    DispatchQueue.global(qos: .userInitiated).async { self.session.stopRunning() }
    dismiss(animated: true)
  }
}
