package uz.prohome.prohome_b2c

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Switches the home-screen icon between the <activity-alias> variants
 * declared in AndroidManifest.xml. Exactly one alias is enabled at a time.
 */
class AppIconChannel(private val context: Context) : MethodChannel.MethodCallHandler {
    companion object {
        const val CHANNEL = "uz.prohome/app_icon"
        val ALIASES = mapOf(
            "default" to "LauncherDefault",
            "green" to "LauncherGreen",
            "dark" to "LauncherDark",
            "juma" to "LauncherJuma",
            "newyear" to "LauncherNewYear",
        )
    }

    private fun component(alias: String) =
        ComponentName(context.packageName, "uz.prohome.prohome_b2c.$alias")

    private fun current(): String {
        val pm = context.packageManager
        for ((key, alias) in ALIASES) {
            val state = pm.getComponentEnabledSetting(component(alias))
            val enabled = when (state) {
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
                // Not changed yet: whatever AndroidManifest.xml declares.
                PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> try {
                    pm.getActivityInfo(
                        component(alias),
                        PackageManager.MATCH_DISABLED_COMPONENTS,
                    ).enabled
                } catch (_: PackageManager.NameNotFoundException) {
                    false
                }
                else -> false
            }
            if (enabled) return key
        }
        return "default"
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "current" -> result.success(current())
            "set" -> {
                val name = call.argument<String>("name") ?: "default"
                val target = ALIASES[name]
                if (target == null) {
                    result.success(false)
                    return
                }
                if (current() == name) {
                    result.success(true)
                    return
                }
                val pm = context.packageManager
                try {
                    // Enable the new one first so the app always has a launcher entry.
                    pm.setComponentEnabledSetting(
                        component(target),
                        PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                        PackageManager.DONT_KILL_APP,
                    )
                    for (alias in ALIASES.values) {
                        if (alias == target) continue
                        pm.setComponentEnabledSetting(
                            component(alias),
                            PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                            PackageManager.DONT_KILL_APP,
                        )
                    }
                    result.success(true)
                } catch (e: Exception) {
                    result.error("ICON", e.message, null)
                }
            }
            else -> result.notImplemented()
        }
    }
}
