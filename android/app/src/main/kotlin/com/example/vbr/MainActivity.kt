package com.example.vbr

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val sessionChannel = "com.vbr.app/session_storage"
    private val networkEventChannel = "com.vbr.app/network_status"
    private val networkMethodChannel = "com.vbr.app/network_status_check"
    private val prefsName = "vbr_session_storage"
    private var networkCallback: ConnectivityManager.NetworkCallback? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    private fun isNetworkAvailable(cm: ConnectivityManager): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                val network = cm.activeNetwork ?: return false
                val caps = cm.getNetworkCapabilities(network) ?: return false
                val hasInternet = caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    hasInternet && caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_SUSPENDED)
                } else {
                    hasInternet
                }
            } else {
                @Suppress("DEPRECATION")
                cm.activeNetworkInfo?.isConnected == true
            }
        } catch (_: Exception) {
            true
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, sessionChannel)
            .setMethodCallHandler { call, result ->
                val prefs = applicationContext.getSharedPreferences(prefsName, Context.MODE_PRIVATE)
                when (call.method) {
                    "write" -> {
                        val key = call.argument<String>("key")
                        val value = call.argument<String>("value")
                        if (key != null && value != null) {
                            prefs.edit().putString(key, value).commit()
                            result.success(true)
                        } else {
                            result.error("INVALID_ARGS", "Missing key or value", null)
                        }
                    }
                    "read" -> {
                        val key = call.argument<String>("key")
                        result.success(if (key != null) prefs.getString(key, null) else null)
                    }
                    "delete" -> {
                        val key = call.argument<String>("key")
                        if (key != null) {
                            prefs.edit().remove(key).commit()
                        }
                        result.success(true)
                    }
                    "clear" -> {
                        prefs.edit().clear().commit()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, networkMethodChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "isConnected") {
                    val cm = applicationContext.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
                    result.success(isNetworkAvailable(cm))
                } else {
                    result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, networkEventChannel)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    if (events == null) return
                    val cm = applicationContext.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
                    mainHandler.post { events.success(isNetworkAvailable(cm)) }

                    val callback = object : ConnectivityManager.NetworkCallback() {
                        override fun onAvailable(network: Network) {
                            mainHandler.post { events.success(isNetworkAvailable(cm)) }
                        }

                        override fun onCapabilitiesChanged(network: Network, networkCapabilities: NetworkCapabilities) {
                            val hasInternet = networkCapabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
                            val active = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                                hasInternet && networkCapabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_SUSPENDED)
                            } else {
                                hasInternet
                            }
                            mainHandler.post { events.success(active) }
                        }

                        override fun onLost(network: Network) {
                            mainHandler.post { events.success(isNetworkAvailable(cm)) }
                        }
                    }

                    networkCallback = callback
                    try {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                            cm.registerDefaultNetworkCallback(callback)
                        } else {
                            val req = NetworkRequest.Builder()
                                .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
                                .build()
                            cm.registerNetworkCallback(req, callback)
                        }
                    } catch (_: Exception) {
                        // Fallback silently; Flutter banner retry timers still handle recovery
                    }
                }

                override fun onCancel(arguments: Any?) {
                    val cb = networkCallback
                    networkCallback = null
                    if (cb != null) {
                        try {
                            val cm = applicationContext.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
                            cm.unregisterNetworkCallback(cb)
                        } catch (_: Exception) {}
                    }
                }
            })
    }
}
