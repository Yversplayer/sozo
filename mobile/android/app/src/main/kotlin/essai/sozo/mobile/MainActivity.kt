package essai.sozo.mobile

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.util.concurrent.Executors
import kotlin.math.min
import kotlin.math.roundToInt

/** La petite mémoire du téléphone, le courrier et le partage. Rien ne sort sans un geste de la personne. */
class MainActivity : FlutterActivity() {
    private val couvertures by lazy { File(filesDir, "couvertures") }

    /** Qui attend une photo, et celles qui servent encore. */
    private var attente: MethodChannel.Result? = null
    private var utiles = emptyList<String>()
    private var fichier: Pair<String, MethodChannel.Result>? = null

    /** Les textes se lisent et s’écrivent l’un après l’autre, dans l’ordre demandé, sans arrêter l’écran. */
    private val textes by lazy { File(filesDir, "manuscrits") }
    private val ecrivain = Executors.newSingleThreadExecutor()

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
                "ouvrirAdresse" -> {
                    val uri = Uri.parse(appel.argument<String>("adresse"))
                    val vue = if (uri.scheme == "mailto") Intent.ACTION_SENDTO else Intent.ACTION_VIEW
                    reponse.success(uri.scheme in listOf("http", "https", "mailto") && ouvrir(Intent(vue, uri)))
                }
                "partager" -> reponse.success(partager(appel.argument("texte")!!, appel.argument("image"), appel.argument<Boolean>("whatsapp") == true))
                "photo" -> reponse.success(garderPhoto(appel.argument("image")!!))
                "dossier" -> reponse.success(couvertures.path)
                "effacerPhotos" -> {
                    couvertures.listFiles()?.forEach { it.delete() }
                    reponse.success(null)
                }
                "lireTexte" -> travailler(reponse) { lireTexte(texteDe(appel.argument("oeuvre")!!, appel.argument("chapitre")!!)) }
                "garderTexte" -> {
                    val texte = appel.argument<String>("texte")!!
                    travailler(reponse) { garderTexte(texteDe(appel.argument("oeuvre")!!, appel.argument("chapitre")!!), texte) }
                }
                "effacerTextes" -> travailler(reponse) { textes.deleteRecursively(); null }
                "garderFichier" -> garderFichier(appel.argument("nom")!!, appel.argument("texte")!!, reponse)
                "choisirPhoto" -> choisirPhoto(appel.argument("garder")!!, reponse)
                else -> reponse.notImplemented()
            }
        }
    }

    private fun travailler(reponse: MethodChannel.Result, f: () -> String?) {
        ecrivain.execute {
            val (rendu, erreur) = try {
                f() to null
            } catch (e: Exception) {
                null to e
            }
            runOnUiThread { if (erreur == null) reponse.success(rendu) else reponse.error("texte", null, null) }
        }
    }

    /** Un nom ne sort jamais du dossier des textes. */
    private fun texteDe(oeuvre: String, chapitre: String): File {
        if (!NOM.matches(oeuvre) || !NOM.matches(chapitre)) throw IOException()
        return File(File(textes, oeuvre), "$chapitre.json")
    }

    /** Si le fichier manque ou est vide, la copie d'avant répond. */
    private fun lireTexte(f: File): String? {
        val avant = File(f.path + ".avant")
        return listOf(f, avant).firstOrNull { it.length() > 0 }?.readText()
    }

    /** Écrit à côté, jusqu'au disque, puis échange. Une copie de la version précédente est refaite toutes les dix minutes. */
    private fun garderTexte(f: File, texte: String): String? {
        f.parentFile!!.mkdirs()
        val passage = File(f.path + ".passage")
        FileOutputStream(passage).use {
            it.write(texte.toByteArray())
            it.fd.sync()
        }
        val avant = File(f.path + ".avant")
        if (f.length() > 0 && System.currentTimeMillis() - avant.lastModified() > 600_000) {
            val copie = File(avant.path + ".passage")
            f.copyTo(copie, overwrite = true)
            if (!copie.renameTo(avant)) throw IOException()
            avant.setLastModified(System.currentTimeMillis())
        }
        if (!passage.renameTo(f)) throw IOException()
        return null
    }

    /** L'image passe par la mémoire de passage de l'application : une seule, remplacée à chaque partage. */
    private fun partager(texte: String, image: ByteArray?, whatsapp: Boolean): Boolean {
        val envoi = Intent(Intent.ACTION_SEND).putExtra(Intent.EXTRA_TEXT, texte).setType("text/plain")
        if (image != null) {
            val uri = try {
                val fichier = File(File(cacheDir, "partage").apply { mkdirs() }, "SOZO.png").apply { writeBytes(image) }
                FileProvider.getUriForFile(this, "$packageName.partage", fichier)
            } catch (e: IOException) {
                return false
            }
            envoi.setType("image/png").putExtra(Intent.EXTRA_STREAM, uri).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            envoi.clipData = android.content.ClipData.newRawUri(null, uri)
        }
        if (!whatsapp) return ouvrir(Intent.createChooser(envoi, null))
        return listOf("com.whatsapp", "com.whatsapp.w4b").any { ouvrir(Intent(envoi).setPackage(it)) }
    }

    private fun ouvrir(i: Intent) = try {
        startActivity(i)
        true
    } catch (e: ActivityNotFoundException) {
        false
    }

    /** Le choix de photos du système : l'application ne reçoit que celle qui est touchée, sans aucune permission. */
    private fun choisirPhoto(garder: List<String>, reponse: MethodChannel.Result) {
        if (attente != null) return reponse.success(null)
        val choix = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) Intent(MediaStore.ACTION_PICK_IMAGES)
        else Intent(Intent.ACTION_GET_CONTENT).addCategory(Intent.CATEGORY_OPENABLE)
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(choix.setType("image/*"), PHOTO)
            attente = reponse
            utiles = garder
        } catch (e: ActivityNotFoundException) {
            reponse.error("photo", null, null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(demande: Int, resultat: Int, donnees: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(demande, resultat, donnees)
        if (demande == FICHIER) return finirFichier(if (resultat == Activity.RESULT_OK) donnees?.data else null)
        if (demande != PHOTO) return
        val reponse = attente ?: return
        attente = null
        val uri = donnees?.data
        if (resultat != Activity.RESULT_OK || uri == null) return reponse.success(null)
        val garder = utiles
        Thread {
            val nom = try {
                poserPhoto(uri, garder)
            } catch (e: Exception) {
                null
            } catch (e: OutOfMemoryError) {
                null
            }
            runOnUiThread { if (nom == null) reponse.error("photo", null, null) else reponse.success(nom) }
        }.start()
    }

    /** La personne choisit où ranger ses données ; l'application n'écrit que là. */
    private fun garderFichier(nom: String, texte: String, reponse: MethodChannel.Result) {
        if (fichier != null) return reponse.success(false)
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(
                Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("application/json").putExtra(Intent.EXTRA_TITLE, nom),
                FICHIER,
            )
            fichier = texte to reponse
        } catch (e: ActivityNotFoundException) {
            reponse.error("fichier", null, null)
        }
    }

    private fun finirFichier(uri: Uri?) {
        val (texte, reponse) = fichier ?: return
        fichier = null
        if (uri == null) return reponse.success(false)
        Thread {
            val fait = try {
                contentResolver.openOutputStream(uri, "wt")!!.use { it.write(texte.toByteArray()) }
                true
            } catch (e: Exception) {
                false
            }
            runOnUiThread { if (fait) reponse.success(true) else reponse.error("fichier", null, null) }
        }.start()
    }

    /** La photo est réduite et copiée dans le dossier de l'application ; l'original n'est pas touché. */
    private fun poserPhoto(uri: Uri, garder: List<String>): String {
        val image = lirePhoto(uri)
        couvertures.mkdirs()
        val nom = "c" + System.currentTimeMillis() + ".jpg"
        val passage = File(couvertures, "passage")
        passage.outputStream().use { if (!image.compress(Bitmap.CompressFormat.JPEG, 82, it)) throw IOException() }
        if (!passage.renameTo(File(couvertures, nom))) throw IOException()
        couvertures.listFiles()?.forEach { if (it.name != nom && it.name !in garder) it.delete() }
        return nom
    }

    /** À l'endroit, et 720 points au plus sur le petit côté. */
    private fun lirePhoto(uri: Uri): Bitmap {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            return ImageDecoder.decodeBitmap(ImageDecoder.createSource(contentResolver, uri)) { d, info, _ ->
                val k = min(1f, 720f / min(info.size.width, info.size.height))
                d.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                d.setTargetSize((info.size.width * k).roundToInt(), (info.size.height * k).roundToInt())
            }
        }
        val mesure = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        contentResolver.openInputStream(uri)!!.use { BitmapFactory.decodeStream(it, null, mesure) }
        val lue = BitmapFactory.Options().apply { inSampleSize = maxOf(1, min(mesure.outWidth, mesure.outHeight) / 720) }
        val brute = contentResolver.openInputStream(uri)!!.use { BitmapFactory.decodeStream(it, null, lue) } ?: throw IOException()
        val tour = when (contentResolver.openInputStream(uri)!!.use { ExifInterface(it) }.getAttributeInt(ExifInterface.TAG_ORIENTATION, 1)) {
            ExifInterface.ORIENTATION_ROTATE_90 -> 90f
            ExifInterface.ORIENTATION_ROTATE_180 -> 180f
            ExifInterface.ORIENTATION_ROTATE_270 -> 270f
            else -> 0f
        }
        val k = min(1f, 720f / min(brute.width, brute.height))
        return Bitmap.createBitmap(brute, 0, 0, brute.width, brute.height, Matrix().apply { setScale(k, k); postRotate(tour) }, true)
    }

    private companion object {
        const val PHOTO = 7
        const val FICHIER = 8
        val NOM = Regex("\\w+")
    }

    /** Depuis Android 10, une application pose ses propres images sans demander l'accès aux photos. */
    private fun garderPhoto(image: ByteArray): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return false
        val fiche = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, "SOZO-" + System.currentTimeMillis() + ".png")
            put(MediaStore.Images.Media.MIME_TYPE, "image/png")
            put(MediaStore.Images.Media.RELATIVE_PATH, "Pictures/SOZO")
            put(MediaStore.Images.Media.IS_PENDING, 1)
        }
        val uri = contentResolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, fiche) ?: return false
        return try {
            contentResolver.openOutputStream(uri)!!.use { it.write(image) }
            contentResolver.update(uri, ContentValues().apply { put(MediaStore.Images.Media.IS_PENDING, 0) }, null, null)
            true
        } catch (e: IOException) {
            contentResolver.delete(uri, null, null)
            false
        }
    }
}
