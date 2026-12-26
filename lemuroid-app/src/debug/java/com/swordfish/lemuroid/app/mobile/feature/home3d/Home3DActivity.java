/*
 * Kelvpad 3D home screen, test build.
 * Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
 */
package com.swordfish.lemuroid.app.mobile.feature.home3d;

import android.content.Intent;
import android.os.Build;
import android.os.Bundle;
import android.util.Log;
import android.view.View;
import android.view.WindowManager;
import android.widget.Toast;
import androidx.core.view.ViewCompat;
import androidx.core.view.WindowCompat;
import androidx.core.view.WindowInsetsCompat;
import androidx.core.view.WindowInsetsControllerCompat;
import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import org.godotengine.godot.Godot;
import org.godotengine.godot.GodotActivity;
import org.godotengine.godot.plugin.GodotPlugin;

/**
 * Shows the Godot home screen (kelvpad-home), packed into the app's assets by scripts/export-home.sh.
 * Written in Java because Godot is compiled with a newer Kotlin than this app.
 */
public class Home3DActivity extends GodotActivity {
    private static final String PACK = "kelvpad-home.pck";
    private static boolean engineUsed = false;
    private boolean ready = false;
    private boolean showing = false;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N || !hasPack()) {
            Log.e("KelvpadHome3D", "3D home screen not available on this phone or build");
            Toast.makeText(getApplicationContext(), "The 3D home screen is not available here", Toast.LENGTH_LONG)
                    .show();
            // GodotActivity must not start the engine, but Android still needs a normal exit.
            finishAndRemoveTask();
            android.os.Process.killProcess(android.os.Process.myPid());
            return;
        }
        super.onCreate(savedInstanceState);
        if (engineUsed) {
            // Android rebuilt this window (a new wallpaper or theme can do that). Godot cannot start twice in one
            // process, so start fresh in a new one instead of closing.
            Log.i("KelvpadHome3D", "window rebuilt, restarting the 3D screen");
            triggerRebirth(null, new Intent(this, Home3DActivity.class));
            return;
        }
        engineUsed = true;
        useWholeScreen();
    }

    // The menu tells the music when it shows and hides, from the moment it has something to show.
    void menuReady() {
        ready = true;
        if (showing) {
            MenuLink.send(this, MenuLinkProvider.SHOWN);
        }
    }

    @Override
    protected void onResume() {
        super.onResume();
        showing = true;
        if (ready) {
            MenuLink.send(this, MenuLinkProvider.SHOWN);
        }
    }

    @Override
    protected void onPause() {
        showing = false;
        if (ready) {
            MenuLink.send(this, MenuLinkProvider.HIDDEN);
        }
        super.onPause();
    }

    /** Test builds: closes the 3D screen and opens it again, for example with the other renderer. */
    void restart() {
        triggerRebirth(null, new Intent(this, Home3DActivity.class));
    }

    // Uses the strip beside the camera hole too, like the game list does, so the two pages line up. Godot leaves
    // room there for system bars that are not even showing.
    private void useWholeScreen() {
        View all = getWindow().getDecorView();
        WindowCompat.setDecorFitsSystemWindows(getWindow(), false);
        ViewCompat.setOnApplyWindowInsetsListener(
                all,
                (view, insets) -> {
                    view.setPadding(0, 0, 0, 0);
                    return WindowInsetsCompat.CONSUMED;
                });
        all.setPadding(0, 0, 0, 0);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            WindowManager.LayoutParams look = getWindow().getAttributes();
            look.layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
            getWindow().setAttributes(look);
        }
    }

    @Override
    public void onWindowFocusChanged(boolean hasFocus) {
        super.onWindowFocusChanged(hasFocus);
        if (hasFocus) {
            useWholeScreen();
            // Full screen; a swipe from the edge shows the bars for a moment.
            WindowInsetsControllerCompat bars =
                    WindowCompat.getInsetsController(getWindow(), getWindow().getDecorView());
            bars.setSystemBarsBehavior(WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
            bars.hide(WindowInsetsCompat.Type.systemBars());
        }
    }

    private boolean hasPack() {
        try (InputStream ignored = getAssets().open(PACK)) {
            return true;
        } catch (IOException e) {
            return false;
        }
    }

    @Override
    public List<String> getCommandLine() {
        List<String> args = new ArrayList<>();
        args.add("--main-pack");
        args.add("res://" + PACK);
        // hides the status and navigation bars
        args.add("--fullscreen");
        if (KelvpadBridge.lightGraphics(this)) {
            args.add("--rendering-method");
            args.add("gl_compatibility");
        }
        args.addAll(super.getCommandLine());
        return args;
    }

    @Override
    public Set<GodotPlugin> getHostPlugins(Godot engine) {
        Set<GodotPlugin> plugins = new HashSet<>();
        plugins.add(new KelvpadBridge(engine));
        return plugins;
    }
}
