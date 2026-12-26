/*
 * Kelvpad's menu music: one player for the 3D menu, the game lists, search and settings, so it never stops in between.
 * Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
 */
package com.swordfish.lemuroid.app.shared.sound

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import com.swordfish.lemuroid.R

/**
 * Lives in the app's main process. Every page reports when it shows and hides; the music plays while at least one does
 * and fades out when none is left (a game, another app, screen off). It continues where it stopped.
 */
object KelvpadMusic {
    private const val VOLUME = 0.2f
    private const val GRACE_MS = 250L // from one page to the next, neither shows for a moment
    private const val OPENING_MS = 3000L
    private const val STEP_MS = 40L

    private val handler = Handler(Looper.getMainLooper())
    private val pages = mutableSetOf<String>()
    private var current: MediaPlayer? = null
    private var next: MediaPlayer? = null
    private var position = 0
    private var volume = 0f
    private var goal = 0f
    private var step = 0f
    private var openingUntil = 0L

    @JvmStatic
    fun pageShown(
        context: Context,
        page: String,
    ) {
        val app = context.applicationContext
        handler.post {
            pages += page
            openingUntil = 0
            handler.removeCallbacks(fadeOut)
            update(app)
        }
    }

    @JvmStatic
    fun pageHidden(page: String) {
        handler.post {
            if (pages.remove(page) && pages.isEmpty()) {
                val wait = openingUntil - SystemClock.uptimeMillis()
                handler.removeCallbacks(fadeOut)
                handler.postDelayed(fadeOut, maxOf(GRACE_MS, wait))
            }
        }
    }

    /** Another of our pages is about to open and may take a moment: keep playing until it shows. */
    @JvmStatic
    fun anotherPageOpens() {
        handler.post { openingUntil = SystemClock.uptimeMillis() + OPENING_MS }
    }

    /** The switch in Settings was changed. */
    fun switched(context: Context) {
        val app = context.applicationContext
        handler.post { if (pages.isNotEmpty()) update(app) }
    }

    private val fadeOut = Runnable { fadeTo(0f, 450) }

    private fun update(app: Context) {
        if (!KelvpadSound.isOn(app, KelvpadSound.MUSIC)) {
            fadeTo(0f, 250)
            return
        }
        if (current == null) {
            start(app)
        }
        fadeTo(VOLUME, 900)
    }

    private fun start(app: Context) {
        val player = load(app) ?: return
        volume = 0f
        player.setVolume(0f, 0f)
        player.seekTo(position)
        current = player
        player.start()
        queueNext(app)
        Log.i("KelvpadMusic", "music playing: true")
    }

    // A second player takes over at the end. Android joins the two without a gap, which its own looping does not promise.
    private fun queueNext(app: Context) {
        val playing = current ?: return
        val following = load(app) ?: return
        following.setVolume(volume, volume)
        next = following
        playing.setNextMediaPlayer(following)
        playing.setOnCompletionListener {
            if (it === current) {
                it.release()
                current = next
                next = null
                queueNext(app)
            }
        }
    }

    private fun load(app: Context): MediaPlayer? {
        val sound =
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                .build()
        val session = (app.getSystemService(Context.AUDIO_SERVICE) as AudioManager).generateAudioSessionId()
        val player = MediaPlayer.create(app, R.raw.kelvpad_menu_music, sound, session)
        if (player == null) {
            Log.w("KelvpadMusic", "the music could not be loaded")
        }
        return player
    }

    private fun stop() {
        val playing = current ?: return
        position = playing.currentPosition
        current = null
        playing.release()
        next?.release()
        next = null
        Log.i("KelvpadMusic", "music playing: false")
    }

    private fun fadeTo(
        level: Float,
        millis: Int,
    ) {
        goal = level
        step = VOLUME * STEP_MS / millis
        handler.removeCallbacks(fade)
        handler.post(fade)
    }

    private val fade =
        object : Runnable {
            override fun run() {
                if (current == null) return
                volume = if (volume < goal) minOf(goal, volume + step) else maxOf(goal, volume - step)
                current?.setVolume(volume, volume)
                next?.setVolume(volume, volume)
                if (volume != goal) {
                    handler.postDelayed(this, STEP_MS)
                } else if (goal == 0f) {
                    stop()
                }
            }
        }
}
