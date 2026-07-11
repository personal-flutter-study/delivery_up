package com.example.delivery_up_poc_1

import android.widget.Toast
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {


    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)


        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger, "com.example.delivery_up_poc_1_m"
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                "toast" -> {
                    val text = call.argument<String>("m")
                    if (text == null) {
                        result.success(false)
                    }
                    Toast.makeText(this, text, Toast.LENGTH_SHORT).show()
                    result.success(true)
                }


            }


        }

    }


}
