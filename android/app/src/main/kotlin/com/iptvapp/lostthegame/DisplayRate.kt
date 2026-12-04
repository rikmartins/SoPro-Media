package com.iptvapp.lostthegame

import android.app.Activity
import android.os.Build
import android.view.Display
import android.view.Surface
import android.view.SurfaceView
import android.view.View
import android.view.ViewGroup
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Frequência do ecrã ao ritmo do vídeo (canal `sopro/display`).
 *
 * O vídeo do mpv é desenhado dentro da superfície do Flutter, por isso o
 * Android não sabe a que ritmo ele anda, como sabe com o ExoPlayer das
 * outras apps. Um canal a 50 imagens/s num ecrã a 60 Hz repete uma imagem
 * em cada seis e o movimento salta. A escolha do modo fica no Dart
 * (`display_rate.dart`), que é onde se testa.
 */
class DisplayRate(private val activity: Activity) {
    fun attach(engine: FlutterEngine) {
        MethodChannel(engine.dartExecutor.binaryMessenger, "sopro/display")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "modes" -> result.success(modes())
                    "setMode" -> {
                        setMode(call.argument<Int>("id") ?: 0)
                        result.success(null)
                    }
                    "setFrameRate" -> {
                        setFrameRate((call.argument<Double>("fps") ?: 0.0).toFloat())
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private val display: Display?
        get() = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            activity.display
        } else {
            @Suppress("DEPRECATION")
            activity.windowManager.defaultDisplay
        }

    /** O modo atual e os que o ecrã aceita (resolução e frequência). */
    private fun modes(): Map<String, Any>? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return null
        val display = display ?: return null
        return mapOf(
            "current" to display.mode.modeId,
            "modes" to display.supportedModes.map {
                mapOf(
                    "id" to it.modeId,
                    "width" to it.physicalWidth,
                    "height" to it.physicalHeight,
                    "hz" to it.refreshRate.toDouble(),
                )
            },
        )
    }

    /** Só vale enquanto a app está à frente; 0 = o modo do sistema. */
    private fun setMode(id: Int) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        val window = activity.window
        val attributes = window.attributes
        if (attributes.preferredDisplayModeId == id) return
        attributes.preferredDisplayModeId = id
        window.attributes = attributes
    }

    /**
     * O mesmo aviso que o ExoPlayer dá (Android 11+): o sistema muda de
     * frequência se a TV o permitir sem interromper a imagem, ou se o
     * utilizador ativou "corresponder à taxa de fotogramas". 0 = sem
     * preferência.
     */
    private fun setFrameRate(fps: Float) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return
        for (view in surfaceViews(activity.window.decorView)) {
            val surface = view.holder.surface
            if (!surface.isValid) continue
            try {
                surface.setFrameRate(fps, Surface.FRAME_RATE_COMPATIBILITY_FIXED_SOURCE)
            } catch (e: Exception) {
                // Valor recusado pelo sistema: fica como estava.
            }
        }
    }

    private fun surfaceViews(view: View): List<SurfaceView> = when (view) {
        is SurfaceView -> listOf(view)
        is ViewGroup -> (0 until view.childCount).flatMap { surfaceViews(view.getChildAt(it)) }
        else -> emptyList()
    }
}
