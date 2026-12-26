/*
 * Kelvpad's sounds outside of games: the soft click, and the switches for clicks and music.
 * Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
 */
package com.swordfish.lemuroid.app.shared.sound

import android.content.Context
import android.media.AudioAttributes
import android.media.SoundPool
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalContext
import com.swordfish.lemuroid.R
import com.swordfish.lemuroid.lib.preferences.SharedPreferencesHelper

object KelvpadSound {
    const val CLICKS = "kelvpad_clicks"
    const val MUSIC = "kelvpad_music"

    /** Turns true together with kelvpad-home/audio/menu_music.ogg; until then Settings hides the music switch. */
    const val HAS_MUSIC = false

    /** Also asked by the 3D menu, which runs in its own process; these preferences can be read from both. */
    @JvmStatic
    fun isOn(
        context: Context,
        key: String,
    ): Boolean = SharedPreferencesHelper.getSharedPreferences(context).getBoolean(key, true)
}

/** A function that plays the click, or does nothing when the user switched clicks off. */
@Composable
fun rememberKelvpadClick(): () -> Unit {
    val context = LocalContext.current.applicationContext
    val pool =
        remember {
            SoundPool.Builder()
                .setMaxStreams(2)
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_GAME)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build(),
                )
                .build()
        }
    val sound = remember { pool.load(context, R.raw.kelvpad_click, 1) }
    DisposableEffect(Unit) { onDispose { pool.release() } }
    return remember {
        {
            if (KelvpadSound.isOn(context, KelvpadSound.CLICKS)) {
                pool.play(sound, 1f, 1f, 1, 0, 1f)
            }
        }
    }
}
