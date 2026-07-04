package com.example.ac_remote

import android.content.Context
import android.hardware.ConsumerIrManager
import android.os.Build
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.ac_remote/ir_blaster"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            val irManager = getSystemService(Context.CONSUMER_IR_SERVICE) as ConsumerIrManager?
            
            if (irManager == null) {
                result.error("UNAVAILABLE", "IR service not found on this device.", null)
                return@setMethodCallHandler
            }

            when (call.method) {
                "hasIrEmitter" -> {
                    result.success(irManager.hasIrEmitter())
                }
                "getCarrierFrequencies" -> {
                    val freqs = irManager.carrierFrequencies
                    val list = mutableListOf<Map<String, Int>>()
                    for (freq in freqs) {
                        list.add(mapOf("min" to freq.minFrequency, "max" to freq.maxFrequency))
                    }
                    result.success(list)
                }
                "transmit" -> {
                    val frequency = call.argument<Int>("frequency")
                    val pattern = call.argument<List<Int>>("pattern")
                    
                    if (frequency != null && pattern != null) {
                        try {
                            irManager.transmit(frequency, pattern.toIntArray())
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("TRANSMIT_FAILED", e.message, null)
                        }
                    } else {
                        result.error("INVALID_ARGUMENTS", "Frequency or pattern is missing.", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}
