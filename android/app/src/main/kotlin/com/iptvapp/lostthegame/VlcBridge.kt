package com.iptvapp.lostthegame

import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.view.TextureRegistry
import org.videolan.libvlc.LibVLC
import org.videolan.libvlc.Media
import org.videolan.libvlc.MediaPlayer
import org.videolan.libvlc.interfaces.IVLCVout

/**
 * VLC (libVLC) a desenhar numa textura do Flutter (canal `sopro/vlc`).
 *
 * O plugin `flutter_vlc_player` desenhava numa vista nativa (TextureView
 * dentro de uma platform view) que com o Flutter atual nem chegava a
 * arrancar. Aqui é como no ExoPlayer do `video_player`: um SurfaceProducer
 * do Flutter, onde o libVLC desenha, e o Dart mostra-o com um `Texture`.
 * Cada leitor tem o seu canal de eventos `sopro/vlc/events/<id>`.
 */
class VlcBridge(private val context: Context) {
    private lateinit var textures: TextureRegistry
    private lateinit var messenger: BinaryMessenger
    private val players = HashMap<Long, VlcTexturePlayer>()

    fun attach(engine: FlutterEngine) {
        textures = engine.renderer
        messenger = engine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "sopro/vlc").setMethodCallHandler { call, result ->
            try {
                handle(call, result)
            } catch (e: Exception) {
                result.error("vlc", e.message ?: e.toString(), null)
            }
        }
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "create") {
            val options = call.argument<List<String>>("options") ?: emptyList()
            val player = VlcTexturePlayer(
                context,
                textures.createSurfaceProducer(),
                options,
                messenger,
            )
            players[player.id] = player
            result.success(player.id)
            return
        }
        val id = (call.argument<Number>("id") ?: -1).toLong()
        val player = players[id]
        if (player == null) {
            // Já foi fechado (ex.: o ecrã saiu enquanto o pedido vinha).
            result.success(null)
            return
        }
        when (call.method) {
            "open" -> player.open(call.argument<String>("url") ?: "")
            "play" -> player.play()
            "pause" -> player.pause()
            "stop" -> player.stop()
            "seek" -> player.seek((call.argument<Number>("ms") ?: 0).toLong())
            "dispose" -> {
                players.remove(id)
                player.dispose()
            }
            else -> {
                result.notImplemented()
                return
            }
        }
        result.success(null)
    }
}

private class VlcTexturePlayer(
    context: Context,
    private val producer: TextureRegistry.SurfaceProducer,
    options: List<String>,
    messenger: BinaryMessenger,
) : TextureRegistry.SurfaceProducer.Callback,
    IVLCVout.OnNewVideoLayoutListener,
    MediaPlayer.EventListener {

    val id: Long = producer.id()

    private val main = Handler(Looper.getMainLooper())
    private val libVlc = LibVLC(context, ArrayList(options))
    private val player = MediaPlayer(libVlc)
    private val events = EventChannel(messenger, "sopro/vlc/events/$id")
    private var sink: EventChannel.EventSink? = null
    private var attached = false
    private var windowWidth = 1920
    private var windowHeight = 1080

    init {
        events.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                sink = events
            }

            override fun onCancel(arguments: Any?) {
                sink = null
            }
        })
        player.setEventListener(this)
        producer.setCallback(this)
        attachSurface()
    }

    private fun attachSurface() {
        val surface = producer.surface ?: return
        val vout = player.getVLCVout()
        if (attached) vout.detachViews()
        vout.setVideoSurface(surface, null)
        vout.setWindowSize(windowWidth, windowHeight)
        vout.attachViews(this)
        attached = true
    }

    override fun onSurfaceAvailable() {
        attachSurface()
    }

    override fun onSurfaceCleanup() {
        if (attached) {
            player.getVLCVout().detachViews()
            attached = false
        }
    }

    override fun onNewVideoLayout(
        vlcVout: IVLCVout,
        width: Int,
        height: Int,
        visibleWidth: Int,
        visibleHeight: Int,
        sarNum: Int,
        sarDen: Int,
    ) {
        if (visibleWidth <= 0 || visibleHeight <= 0) return
        // Desenha à resolução do vídeo, sem escalar: quem escala é o Flutter.
        if (visibleWidth != windowWidth || visibleHeight != windowHeight) {
            windowWidth = visibleWidth
            windowHeight = visibleHeight
            vlcVout.setWindowSize(windowWidth, windowHeight)
        }
        send(
            mapOf(
                "event" to "video",
                "width" to visibleWidth,
                "height" to visibleHeight,
                "sarNum" to sarNum,
                "sarDen" to sarDen,
            )
        )
    }

    override fun onEvent(event: MediaPlayer.Event) {
        when (event.type) {
            MediaPlayer.Event.Opening -> send(mapOf("event" to "opening"))
            MediaPlayer.Event.Buffering ->
                send(mapOf("event" to "buffering", "percent" to event.getBuffering().toDouble()))
            MediaPlayer.Event.Playing -> send(mapOf("event" to "playing"))
            MediaPlayer.Event.Paused -> send(mapOf("event" to "paused"))
            MediaPlayer.Event.Stopped -> send(mapOf("event" to "stopped"))
            MediaPlayer.Event.EndReached -> send(mapOf("event" to "ended"))
            MediaPlayer.Event.EncounteredError -> send(mapOf("event" to "error"))
            MediaPlayer.Event.TimeChanged ->
                send(mapOf("event" to "time", "ms" to event.getTimeChanged()))
            MediaPlayer.Event.LengthChanged ->
                send(mapOf("event" to "length", "ms" to event.getLengthChanged()))
            MediaPlayer.Event.Vout -> send(mapOf("event" to "vout", "count" to event.getVoutCount()))
        }
    }

    /** O EventSink só pode ser usado na thread principal. */
    private fun send(data: Map<String, Any>) {
        if (Looper.myLooper() == Looper.getMainLooper()) {
            sink?.success(data)
        } else {
            main.post { sink?.success(data) }
        }
    }

    fun open(url: String) {
        val media = Media(libVlc, Uri.parse(url))
        player.setMedia(media)
        media.release()
        player.play()
    }

    fun play() = player.play()

    fun pause() = player.pause()

    fun stop() = player.stop()

    fun seek(ms: Long) {
        player.setTime(ms)
    }

    fun dispose() {
        events.setStreamHandler(null)
        sink = null
        player.setEventListener(null)
        producer.setCallback(null)
        // Parar pode demorar (fecha a ligação ao servidor): fora da thread
        // principal. A textura só é largada depois do VLC.
        Thread {
            try {
                player.stop()
                player.getVLCVout().detachViews()
                player.release()
                libVlc.release()
            } catch (e: Exception) {
                // Já estava a fechar.
            }
            main.post { producer.release() }
        }.start()
    }
}
