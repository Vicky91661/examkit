package `in`.examkit.examkit

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.Parcelable
import android.provider.OpenableColumns
import android.util.Log
import android.view.WindowManager
import android.webkit.MimeTypeMap
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import kotlin.concurrent.thread

// FlutterFragmentActivity is required by local_auth (fingerprint prompt).
class MainActivity : FlutterFragmentActivity() {
    private var shareChannel: MethodChannel? = null
    private var dartReady = false
    private val pending = mutableListOf<List<Map<String, String>>>()
    private val main = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "examkit/window")
            .setMethodCallHandler { call, result ->
                if (call.method == "setSecure") {
                    val secure = call.argument<Boolean>("secure") ?: false
                    if (secure) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        // Picked documents (Google Drive and other clouds) copied into the
        // cache here rather than by the picker, so the app can show how much
        // has downloaded.
        val content = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "examkit/content")
        content.setMethodCallHandler { call, result ->
            if (call.method != "copy") return@setMethodCallHandler result.notImplemented()
            val uri = Uri.parse(call.argument<String>("uri") ?: return@setMethodCallHandler result.error("args", "uri", null))
            val id = call.argument<Int>("id") ?: 0
            thread(name = "content-copy") {
                try {
                    val path = copyWithProgress(uri) { done, total ->
                        main.post { content.invokeMethod("progress", mapOf("id" to id, "done" to done, "total" to total)) }
                    }
                    main.post { result.success(path) }
                } catch (e: Throwable) {
                    Log.w(TAG, "Could not copy picked file $uri", e)
                    main.post { result.error("copy", e.message ?: e.javaClass.simpleName, null) }
                }
            }
        }
        // Files shared into the app or opened with it. The app is told once
        // it is ready ("ready" hands over anything that arrived before).
        shareChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "examkit/share").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "ready") {
                    dartReady = true
                    result.success(pending.flatten())
                    pending.clear()
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Not again after a rotation, or when reopened from recent apps.
        val fromHistory = ((intent?.flags ?: 0) and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0
        if (savedInstanceState == null && !fromHistory) receive(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        receive(intent)
    }

    /** Copies shared files into the cache on a background thread. Never throws. */
    private fun receive(intent: Intent?) {
        val uris = try {
            sharedUris(intent ?: return)
        } catch (e: Exception) {
            Log.w(TAG, "Could not read shared intent", e)
            emptyList()
        }
        if (uris.isEmpty()) return
        val fallbackType = intent?.type
        thread(name = "share-in") {
            val dir = File(cacheDir, "shared_in")
            try {
                dir.deleteRecursively()
                dir.mkdirs()
            } catch (_: Exception) {}
            val items = uris.mapIndexed { i, uri -> copy(uri, fallbackType, File(dir, "$i")) }
            main.post { deliver(items) }
        }
    }

    private fun deliver(items: List<Map<String, String>>) {
        val channel = shareChannel
        if (dartReady && channel != null) {
            channel.invokeMethod("shared", items)
        } else {
            pending.add(items)
        }
    }

    private fun sharedUris(intent: Intent): List<Uri> = when (intent.action) {
        Intent.ACTION_VIEW -> listOfNotNull(intent.data)
        Intent.ACTION_SEND -> listOfNotNull(intent.parcelableExtra<Uri>(Intent.EXTRA_STREAM))
        Intent.ACTION_SEND_MULTIPLE -> intent.parcelableList<Uri>(Intent.EXTRA_STREAM)
        else -> emptyList()
    }

    /** One file: {path, name, mime}, or {error} when it can't be read. */
    private fun copy(uri: Uri, fallbackType: String?, dir: File): Map<String, String> {
        return try {
            val mime = (try { contentResolver.getType(uri) } catch (_: Exception) { null })
                ?: fallbackType ?: ""
            val name = safeName(displayName(uri), mime)
            dir.mkdirs()
            val target = File(dir, name)
            val input = if (uri.scheme == "file") {
                File(uri.path ?: "").inputStream()
            } else {
                contentResolver.openInputStream(uri) ?: throw IllegalStateException("No stream")
            }
            input.use { src ->
                FileOutputStream(target).use { out ->
                    val buf = ByteArray(64 * 1024)
                    var total = 0L
                    while (true) {
                        val n = src.read(buf)
                        if (n < 0) break
                        total += n
                        if (total > MAX_BYTES) throw IllegalStateException("File too large")
                        out.write(buf, 0, n)
                    }
                }
            }
            mapOf("path" to target.path, "name" to name, "mime" to mime)
        } catch (e: Throwable) {
            Log.w(TAG, "Could not copy shared file $uri", e)
            mapOf("error" to (e.message ?: e.javaClass.simpleName))
        }
    }

    /**
     * Copies a picked document into the cache, reporting (bytes so far, or
     * -1 before the first byte; total, or -1 when the provider doesn't say)
     * at most every 100 ms. Returns the copy's path.
     */
    private fun copyWithProgress(uri: Uri, progress: (Long, Long) -> Unit): String {
        val total = fileSize(uri)
        val mime = try { contentResolver.getType(uri) } catch (_: Exception) { null } ?: ""
        val dir = File(cacheDir, "picked/${System.nanoTime()}").apply { mkdirs() }
        val target = File(dir, safeName(displayName(uri), mime))
        // Size known, nothing read yet: Google Drive downloads the whole file
        // inside openInputStream, so there is no progress to report until it
        // returns.
        progress(-1, total)
        val input = contentResolver.openInputStream(uri) ?: throw IllegalStateException("No stream")
        try {
            input.use { src ->
                FileOutputStream(target).use { out ->
                    val buf = ByteArray(64 * 1024)
                    var done = 0L
                    var last = 0L
                    while (true) {
                        val n = src.read(buf)
                        if (n < 0) break
                        done += n
                        if (done > MAX_BYTES) throw IllegalStateException("File too large")
                        out.write(buf, 0, n)
                        val now = System.currentTimeMillis()
                        if (now - last > 100) {
                            last = now
                            progress(done, total)
                        }
                    }
                    progress(done, total)
                }
            }
        } catch (e: Throwable) {
            dir.deleteRecursively()
            throw e
        }
        return target.path
    }

    private fun fileSize(uri: Uri): Long = try {
        contentResolver.query(uri, arrayOf(OpenableColumns.SIZE), null, null, null)?.use { c ->
            val i = c.getColumnIndex(OpenableColumns.SIZE)
            if (i >= 0 && c.moveToFirst() && !c.isNull(i)) c.getLong(i) else -1L
        } ?: -1L
    } catch (_: Exception) {
        -1L
    }

    private fun displayName(uri: Uri): String? {
        if (uri.scheme == "file") return uri.lastPathSegment
        return try {
            contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
                val i = c.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (i >= 0 && c.moveToFirst()) c.getString(i) else null
            }
        } catch (_: Exception) {
            null
        }
    }

    /** A plain file name with an extension that matches the type. */
    private fun safeName(raw: String?, mime: String): String {
        var name = (raw ?: "").substringAfterLast('/').replace(Regex("[^A-Za-z0-9._ -]"), "_").trim()
        if (name.isEmpty() || name.startsWith(".")) name = "shared_${System.currentTimeMillis()}$name"
        if (!name.contains('.')) {
            val ext = MimeTypeMap.getSingleton().getExtensionFromMimeType(mime)
            if (ext != null) name = "$name.$ext"
        }
        return name.take(120)
    }

    @Suppress("DEPRECATION")
    private inline fun <reified T : Parcelable> Intent.parcelableExtra(key: String): T? =
        if (Build.VERSION.SDK_INT >= 33) getParcelableExtra(key, T::class.java) else getParcelableExtra(key) as? T

    @Suppress("DEPRECATION")
    private inline fun <reified T : Parcelable> Intent.parcelableList(key: String): List<T> =
        (if (Build.VERSION.SDK_INT >= 33) getParcelableArrayListExtra(key, T::class.java)
        else getParcelableArrayListExtra<T>(key)) ?: emptyList()

    companion object {
        private const val TAG = "ExamKitShareIn"
        private const val MAX_BYTES = 60L * 1024 * 1024
    }
}
