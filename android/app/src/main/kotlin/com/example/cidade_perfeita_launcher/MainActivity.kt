package com.example.cidade_perfeita_lancador

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "samp_launcher"

    override fun configureFlutterEngine(
        flutterEngine: FlutterEngine
    ) {

        super.configureFlutterEngine(
            flutterEngine
        )

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler {

            call,
            result ->

            when (call.method) {

                "startGame" -> {

                    iniciarJogo()

                    result.success(true)
                }

                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun iniciarJogo() {

        try {

            val intent = packageManager
                .getLaunchIntentForPackage(
                    "com.rockstargames.gtasa"
                )

            if (intent != null) {

                startActivity(intent)

            } else {

                val playStoreIntent = Intent(
                    Intent.ACTION_VIEW,
                    Uri.parse(
                        "market://details?id=com.rockstargames.gtasa"
                    )
                )

                startActivity(playStoreIntent)
            }

        } catch (e: Exception) {

            e.printStackTrace()
        }
    }
}
