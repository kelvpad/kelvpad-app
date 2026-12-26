/*
 * Kelvpad 3D home screen, test build.
 * Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
 */
package com.swordfish.lemuroid.app.mobile.feature.home3d;

import android.app.ActivityManager;
import android.app.ApplicationExitInfo;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.BatteryManager;
import android.os.Build;
import android.os.Debug;
import android.os.PowerManager;
import android.os.Process;
import android.os.SystemClock;
import android.util.Log;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/** Collects facts about the phone and this app for the test results page. */
final class PhoneInfo {
    private static final long MB = 1024L * 1024L;
    private static final long THREE_DAYS_MS = 3L * 24 * 60 * 60 * 1000;

    private PhoneInfo() {}

    static String toJson(Context context) {
        JSONObject info = new JSONObject();
        try {
            info.put("model", Build.MANUFACTURER + " " + Build.MODEL);
            info.put("android", Build.VERSION.RELEASE);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                info.put("since_start_ms", SystemClock.elapsedRealtime() - Process.getStartElapsedRealtime());
            }

            ActivityManager manager = (ActivityManager) context.getSystemService(Context.ACTIVITY_SERVICE);
            ActivityManager.MemoryInfo memory = new ActivityManager.MemoryInfo();
            manager.getMemoryInfo(memory);
            info.put("phone_mb", memory.totalMem / MB);
            info.put("free_mb", memory.availMem / MB);
            Debug.MemoryInfo own = new Debug.MemoryInfo();
            Debug.getMemoryInfo(own);
            info.put("app_mb", own.getTotalPss() / 1024);
            JSONObject parts = new JSONObject();
            for (String part : new String[] {"java-heap", "native-heap", "code", "stack", "graphics", "private-other"}) {
                String kb = own.getMemoryStat("summary." + part);
                if (kb != null) {
                    parts.put(part, Integer.parseInt(kb) / 1024);
                }
            }
            info.put("memory_parts", parts);

            Intent battery = context.registerReceiver(null, new IntentFilter(Intent.ACTION_BATTERY_CHANGED));
            if (battery != null) {
                info.put("battery_c", battery.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, 0) / 10.0);
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                PowerManager power = (PowerManager) context.getSystemService(Context.POWER_SERVICE);
                info.put("heat", power.getCurrentThermalStatus());
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                addExits(context, manager, info);
            }
        } catch (JSONException | RuntimeException e) {
            Log.w("KelvpadHome3D", "phoneInfo", e);
        }
        return info.toString();
    }

    @androidx.annotation.RequiresApi(Build.VERSION_CODES.R)
    private static void addExits(Context context, ActivityManager manager, JSONObject info) throws JSONException {
        JSONArray crashes = new JSONArray();
        JSONArray closed = new JSONArray();
        SimpleDateFormat time = new SimpleDateFormat("MMM d HH:mm", Locale.US);
        for (ApplicationExitInfo exit : manager.getHistoricalProcessExitReasons(context.getPackageName(), 0, 20)) {
            if (System.currentTimeMillis() - exit.getTimestamp() > THREE_DAYS_MS) {
                continue;
            }
            String line = time.format(new Date(exit.getTimestamp())) + ", " + part(exit.getProcessName());
            switch (exit.getReason()) {
                case ApplicationExitInfo.REASON_CRASH:
                case ApplicationExitInfo.REASON_CRASH_NATIVE:
                    crashes.put(line + ", crashed: " + exit.getDescription());
                    break;
                case ApplicationExitInfo.REASON_ANR:
                    crashes.put(line + ", froze: " + exit.getDescription());
                    break;
                case ApplicationExitInfo.REASON_LOW_MEMORY:
                    closed.put(line);
                    break;
                default:
                    break;
            }
        }
        info.put("crashes", crashes);
        info.put("closed", closed);
    }

    private static String part(String processName) {
        if (processName.endsWith(":home3d")) {
            return "3D screen";
        }
        return processName.endsWith(":game") ? "game" : "normal app";
    }
}
