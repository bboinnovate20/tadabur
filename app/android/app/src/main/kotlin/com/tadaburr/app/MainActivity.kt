package com.tadaburr.app

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        CancelledTakes.install()
        super.onCreate(savedInstanceState)
    }
}
