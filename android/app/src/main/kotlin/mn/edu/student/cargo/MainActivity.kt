package mn.edu.student.cargo

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.google.mlkit.vision.codescanner.GmsBarcodeScanning

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "cargo/barcode_scanner")
            .setMethodCallHandler { call, result ->
                if (call.method != "scan") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                GmsBarcodeScanning.getClient(this).startScan()
                    .addOnSuccessListener { barcode -> result.success(barcode.rawValue) }
                    .addOnCanceledListener { result.success(null) }
                    .addOnFailureListener { error -> result.error("SCAN_FAILED", error.message, null) }
            }
    }
}
