/*
 * Kelvpad 3D home screen, test build.
 * Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
 */
package com.swordfish.lemuroid.app.mobile.feature.home3d;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.util.Log;
import com.swordfish.lemuroid.app.mobile.feature.main.MainActivity;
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
                    activity.startActivity(intent);
                });
    }

    /** The console opened last from this screen, or an empty text. */
    @UsedByGodot
    public String lastSystem() {
        Activity activity = getActivity();
        return activity == null ? "" : prefs(activity).getString(LAST, "");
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

    // The app keeps Game Boy and Game Boy Color in separate lists. "gb" opens Game Boy only for now.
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
