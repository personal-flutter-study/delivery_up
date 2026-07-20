package com.example.delivery_up_poc_5

import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {


    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)


        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.delivery_up_poc_5_m"
        ).setMethodCallHandler { call, result ->


            when (call.method) {


                "t" -> {


                    val txt = call.argument<String>("m")

                    if (txt == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }


                    Toast.makeText(this, txt, Toast.LENGTH_SHORT).show()


                    result.success(true)
                    return@setMethodCallHandler

                }


            }
        }


    }

}
