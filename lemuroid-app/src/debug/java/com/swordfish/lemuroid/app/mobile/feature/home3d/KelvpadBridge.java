/*
 * Kelvpad 3D home screen, test build.
 * Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
 */
package com.swordfish.lemuroid.app.mobile.feature.home3d;

import android.app.Activity;
import android.app.ActivityOptions;
import android.content.ContentProviderClient;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.util.Log;
import com.swordfish.lemuroid.app.mobile.feature.main.MainActivity;
import com.swordfish.lemuroid.app.shared.sound.KelvpadSound;
import com.swordfish.lemuroid.lib.library.MetaSystemID;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;

/** The Android side of kelvpad-home/scripts/kelvpad_bridge.gd. */
public class KelvpadBridge extends GodotPlugin {
    private static final String PREFS = "kelvpad_home3d";
    private static final String LAST = "last_system";

    public KelvpadBridge(Godot godot) {
        super(godot);
    }

    @Override
    public String getPluginName() {
        // Not "KelvpadBridge": that is the script's class name in Godot, and the two would clash.
        return "KelvpadApp";
    }

    /** Opens the game list for a KelvpadSystems key. */
    @UsedByGodot
    public void openSystem(String key) {
        Activity activity = getActivity();
        MetaSystemID system = toMetaSystem(key);
        Log.i("KelvpadHome3D", "openSystem " + key + " -> " + system);
        if (activity == null || system == null) {
            return;
        }
        prefs(activity).edit().putString(LAST, key).apply();
        runOnUiThread(
                () -> {
                    Intent intent = new Intent(activity, MainActivity.class);
                    intent.putExtra(MainActivity.EXTRA_OPEN_SYSTEM, system.name());
                    // The 3D screen has already faded to the game list's first picture, so no animation here.
                    activity.startActivity(
                            intent, ActivityOptions.makeCustomAnimation(activity, 0, 0).toBundle());
                });
    }

    /** Opens the app's own "search" or "settings" screen. */
    @UsedByGodot
    public void openScreen(String screen) {
        Activity activity = getActivity();
        Log.i("KelvpadHome3D", "openScreen " + screen);
        if (activity == null) {
            return;
        }
        runOnUiThread(
                () -> {
                    Intent intent = new Intent(activity, MainActivity.class);
                    intent.putExtra(MainActivity.EXTRA_OPEN_SCREEN, screen);
                    activity.startActivity(
                            intent,
                            ActivityOptions.makeCustomAnimation(
                                            activity, android.R.anim.fade_in, android.R.anim.fade_out)
                                    .toBundle());
                });
    }

    /** Starts the rest of the app quietly behind the menu, so the first game list opens without a wait. */
    @Override
    public void onGodotMainLoopStarted() {
        Activity activity = getActivity();
        if (activity == null) {
            return;
        }
        Context app = activity.getApplicationContext();
        new Thread(
                        () -> {
                            try {
                                // Asking for a provider that lives in the app's main process starts that process.
                                ContentProviderClient client =
                                        app.getContentResolver()
                                                .acquireUnstableContentProviderClient(
                                                        app.getPackageName() + ".warmup");
                                Log.i("KelvpadHome3D", "app ready behind the menu: " + (client != null));
                                if (client != null) {
                                    client.close();
                                }
                            } catch (RuntimeException e) {
                                Log.w("KelvpadHome3D", "could not start the app early", e);
                            }
                        })
                .start();
    }

    /** Whether "clicks" or "music" is switched on in Settings. */
    @UsedByGodot
    public boolean soundOn(String what) {
        Activity activity = getActivity();
        boolean on =
                activity == null
                        || KelvpadSound.isOn(
                                activity, what.equals("music") ? KelvpadSound.MUSIC : KelvpadSound.CLICKS);
        Log.i("KelvpadHome3D", "soundOn " + what + " " + on);
        return on;
    }

    /** The console opened last from this screen, or an empty text. */
    @UsedByGodot
    public String lastSystem() {
        Activity activity = getActivity();
        return activity == null ? "" : prefs(activity).getString(LAST, "");
    }

    static boolean lightGraphics(Context context) {
        return prefs(context).getBoolean("light_graphics", false);
    }

    /** Restarts the 3D screen with Godot's other renderer ("full" is the normal one). */
    @UsedByGodot
    public void switchGraphics() {
        Activity activity = getActivity();
        if (!(activity instanceof Home3DActivity)) {
            return;
        }
        boolean light = !lightGraphics(activity);
        Log.i("KelvpadHome3D", "switchGraphics light=" + light);
        prefs(activity).edit().putBoolean("light_graphics", light).commit();
        runOnUiThread(((Home3DActivity) activity)::restart);
    }

    /** Facts for the test results page, as JSON. Stays on the phone unless the user presses Share. */
    @UsedByGodot
    public String phoneInfo() {
        Activity activity = getActivity();
        return activity == null ? "{}" : PhoneInfo.toJson(activity);
    }

    /** Opens Android's share menu; the user picks where the text goes. */
    @UsedByGodot
    public void shareText(String text) {
        Activity activity = getActivity();
        if (activity == null) {
            return;
        }
        Log.i("KelvpadHome3D", "shareText " + text.length());
        runOnUiThread(
                () -> {
                    Intent send = new Intent(Intent.ACTION_SEND);
                    send.setType("text/plain");
                    send.putExtra(Intent.EXTRA_SUBJECT, "Kelvpad phone test");
                    send.putExtra(Intent.EXTRA_TEXT, text);
                    activity.startActivity(Intent.createChooser(send, "Share test results"));
                });
    }

    private static SharedPreferences prefs(Context context) {
        return context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }

    // "gb" also shows Game Boy Color games: see KelvpadGamesViewModel.
    private static MetaSystemID toMetaSystem(String key) {
        switch (key) {
            case "nes":
                return MetaSystemID.NES;
            case "snes":
                return MetaSystemID.SNES;
            case "n64":
                return MetaSystemID.N64;
            case "psx":
                return MetaSystemID.PSX;
            case "psp":
                return MetaSystemID.PSP;
            case "gb":
                return MetaSystemID.GB;
            case "gba":
                return MetaSystemID.GBA;
            case "nds":
                return MetaSystemID.NDS;
            case "atari2600":
                return MetaSystemID.ATARI2600;
            case "atari7800":
                return MetaSystemID.ATARI7800;
            case "lynx":
                return MetaSystemID.LYNX;
            case "pce":
                return MetaSystemID.PC_ENGINE;
            case "ngp":
                return MetaSystemID.NGP;
            case "ws":
                return MetaSystemID.WS;
            default:
                return null;
        }
    }
}
