/*
 * Kelvpad 3D home screen, test build.
 * Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
 */
package com.swordfish.lemuroid.app.mobile.feature.home3d;

import android.content.ContentProviderClient;
import android.content.Context;
import android.os.Binder;
import android.os.Bundle;
import android.os.RemoteException;
import android.util.Log;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** The 3D menu's line to the app's main process (MenuLinkProvider). Messages go out one by one, in order. */
final class MenuLink {
    private static final ExecutorService LINE = Executors.newSingleThreadExecutor();
    private static final Binder ALIVE = new Binder();
    // Kept open: Android then treats the main process, which plays the music, as part of what is on screen.
    private static ContentProviderClient client;

    private MenuLink() {}

    static void send(Context context, String message) {
        Context app = context.getApplicationContext();
        LINE.execute(
                () -> {
                    for (int attempt = 0; attempt < 2; attempt++) {
                        try {
                            if (client == null) {
                                // Asking for a provider that lives in the main process starts that process.
                                client =
                                        app.getContentResolver()
                                                .acquireUnstableContentProviderClient(
                                                        app.getPackageName() + ".menulink");
                                Log.i("KelvpadHome3D", "app ready behind the menu: " + (client != null));
                            }
                            if (client != null) {
                                Bundle extras = new Bundle();
                                extras.putBinder(MenuLinkProvider.ALIVE, ALIVE);
                                client.call(message, null, extras);
                            }
                            return;
                        } catch (RemoteException | RuntimeException e) {
                            Log.w("KelvpadHome3D", "the app's main process went away", e);
                            client = null;
                        }
                    }
                });
    }
}
