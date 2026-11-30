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
        // Faol qurilmalar ro'yxatida "Android" emas, model ko'rinsin.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "uz.prohome/device",
        ).setMethodCallHandler { call, result ->
            if (call.method == "model") {
                val maker = android.os.Build.MANUFACTURER.replaceFirstChar { it.uppercase() }
                // Tijoriy nom ("Redmi Note 13") — Build.MODEL esa "23124RA7EO"
                // kabi kod. Xiaomi/Samsung/Huawei tizim xususiyatlarida saqlaydi.
                val model = marketName() ?: android.os.Build.MODEL
                result.success(if (model.startsWith(maker, ignoreCase = true)) model else "$maker $model")
            } else {
                result.notImplemented()
            }
        }
    }

    private fun marketName(): String? {
        val keys = listOf(
            "ro.product.marketname",
            "ro.product.vendor.marketname",
            "ro.config.marketing_name",
        )
        return try {
            val sp = Class.forName("android.os.SystemProperties")
            val get = sp.getMethod("get", String::class.java)
            keys.map { (get.invoke(null, it) as? String).orEmpty().trim() }
                .firstOrNull { it.isNotEmpty() }
        } catch (_: Throwable) {
            null
        }
    }
}
