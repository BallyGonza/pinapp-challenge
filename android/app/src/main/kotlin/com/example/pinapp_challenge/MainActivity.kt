package com.example.pinapp_challenge

import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.BufferedReader
import java.net.HttpURLConnection
import java.net.URL
import org.json.JSONArray

/**
 * Method channel used by the Flutter side to request comments for a post.
 * Comment fetching happens entirely here, on the native side, per the
 * project's mission constraint that comments must never be fetched by Dio
 * or any other Dart HTTP client.
 */
private const val COMMENTS_CHANNEL = "com.example.pinapp_challenge/comments"
private const val COMMENTS_BASE_URL = "https://jsonplaceholder.typicode.com"

class MainActivity : FlutterActivity() {
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, COMMENTS_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "getComments") {
                    val postId = call.argument<Int>("postId")
                    if (postId == null) {
                        result.error("NETWORK_ERROR", "Missing postId argument", null)
                        return@setMethodCallHandler
                    }
                    fetchComments(postId, result)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun fetchComments(postId: Int, result: MethodChannel.Result) {
        Thread {
            var connection: HttpURLConnection? = null
            try {
                val url = URL("$COMMENTS_BASE_URL/comments?postId=$postId")
                connection = (url.openConnection() as HttpURLConnection).apply {
                    requestMethod = "GET"
                    connectTimeout = 10_000
                    readTimeout = 10_000
                }

                val statusCode = connection.responseCode
                if (statusCode !in 200..299) {
                    mainHandler.post {
                        result.error("SERVER_ERROR", "HTTP $statusCode", null)
                    }
                    return@Thread
                }

                val body = connection.inputStream.bufferedReader().use(BufferedReader::readText)
                val comments = parseComments(body)

                mainHandler.post { result.success(comments) }
            } catch (exception: org.json.JSONException) {
                mainHandler.post {
                    result.error("PARSE_ERROR", exception.message, null)
                }
            } catch (exception: Exception) {
                mainHandler.post {
                    result.error("NETWORK_ERROR", exception.message, null)
                }
            } finally {
                connection?.disconnect()
            }
        }.start()
    }

    private fun parseComments(body: String): List<Map<String, Any?>> {
        val jsonArray = JSONArray(body)
        val comments = mutableListOf<Map<String, Any?>>()

        for (index in 0 until jsonArray.length()) {
            val item = jsonArray.getJSONObject(index)
            comments.add(
                mapOf(
                    "id" to item.getInt("id"),
                    "postId" to item.getInt("postId"),
                    "name" to item.getString("name"),
                    "email" to item.getString("email"),
                    "body" to item.getString("body"),
                ),
            )
        }

        return comments
    }
}
