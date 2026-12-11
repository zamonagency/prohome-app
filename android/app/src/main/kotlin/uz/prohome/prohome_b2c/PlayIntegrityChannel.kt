package uz.prohome.prohome_b2c

import android.content.Context
import com.google.android.play.core.integrity.IntegrityManagerFactory
import com.google.android.play.core.integrity.StandardIntegrityManager.PrepareIntegrityTokenRequest
import com.google.android.play.core.integrity.StandardIntegrityManager.StandardIntegrityTokenProvider
import com.google.android.play.core.integrity.StandardIntegrityManager.StandardIntegrityTokenRequest
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Play Integrity API (Standard request) uchun Flutter <-> native kanal.
 *
 * Ikki bosqich: "prepare" ilova ishga tushganda bir marta (tayyorgarlik,
 * bir necha soniya davom etishi mumkin), "requestToken" esa har safar
 * sezgir amaldan (masalan hamyon/boost) oldin, tezkor.
 */
class PlayIntegrityChannel(context: Context) : MethodChannel.MethodCallHandler {
    companion object {
        const val CHANNEL = "prohome.uz/play_integrity"
    }

    private val manager = IntegrityManagerFactory.createStandard(context.applicationContext)
    private var tokenProvider: StandardIntegrityTokenProvider? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "prepare" -> prepare(call, result)
            "requestToken" -> requestToken(call, result)
            else -> result.notImplemented()
        }
    }

    private fun prepare(call: MethodCall, result: MethodChannel.Result) {
        val cloudProjectNumber = (call.argument<Number>("cloudProjectNumber") ?: 0L).toLong()
        manager
            .prepareIntegrityToken(
                PrepareIntegrityTokenRequest.builder()
                    .setCloudProjectNumber(cloudProjectNumber)
                    .build()
            )
            .addOnSuccessListener { provider ->
                tokenProvider = provider
                result.success(true)
            }
            .addOnFailureListener { e -> result.error("prepare_failed", e.message, null) }
    }

    private fun requestToken(call: MethodCall, result: MethodChannel.Result) {
        val provider = tokenProvider
        if (provider == null) {
            result.error(
                "not_prepared",
                "prepareIntegrityToken hali muvaffaqiyatli chaqirilmagan",
                null,
            )
            return
        }
        val requestHash = call.argument<String>("requestHash") ?: ""
        provider
            .request(
                StandardIntegrityTokenRequest.builder()
                    .setRequestHash(requestHash)
                    .build()
            )
            .addOnSuccessListener { tok -> result.success(tok.token()) }
            .addOnFailureListener { e -> result.error("request_failed", e.message, null) }
    }
}
