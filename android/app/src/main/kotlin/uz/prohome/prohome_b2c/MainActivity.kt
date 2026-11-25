package uz.prohome.prohome_b2c

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PlayIntegrityChannel.CHANNEL,
        ).setMethodCallHandler(PlayIntegrityChannel(this))
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AppIconChannel.CHANNEL,
        ).setMethodCallHandler(AppIconChannel(applicationContext))
    }
}
