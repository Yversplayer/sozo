package essai.sozo.mobile

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** La petite mémoire du téléphone, et l'ouverture du courrier. Rien d'autre ne sort de l'application. */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val memoire = getSharedPreferences("sozo", Context.MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sozo/telephone").setMethodCallHandler { appel, reponse ->
            when (appel.method) {
                "lire" -> reponse.success(memoire.getString("etat", null))
                "garder" -> {
                    memoire.edit().putString("etat", appel.argument<String>("texte")).apply()
                    reponse.success(null)
                }
                "courrier" -> try {
                    startActivity(Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:" + appel.argument<String>("adresse"))))
                    reponse.success(true)
                } catch (e: ActivityNotFoundException) {
                    reponse.success(false)
                }
                else -> reponse.notImplemented()
            }
        }
    }
}
