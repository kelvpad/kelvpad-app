/*
 * Kelvpad 3D home screen, test build.
 * Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
 */
package com.swordfish.lemuroid.app.mobile.feature.home3d;

import android.content.ContentProvider;
import android.content.ContentValues;
import android.database.Cursor;
import android.net.Uri;
import android.os.Bundle;
import android.os.IBinder;
import android.os.RemoteException;
import com.swordfish.lemuroid.app.shared.sound.KelvpadMusic;

/**
 * Lets the 3D menu, which runs in its own process, reach the app's main process: to start it early, and to tell the music
 * whether the menu is showing. Holds no data. See MenuLink.
 */
public class MenuLinkProvider extends ContentProvider {
    static final String SHOWN = "shown";
    static final String HIDDEN = "hidden";
    static final String OPENING = "opening";
    static final String ALIVE = "alive";
    private static final String PAGE = "3D menu";
    private IBinder menu;

    @Override
    public boolean onCreate() {
        return true;
    }

    @Override
    public synchronized Bundle call(String method, String arg, Bundle extras) {
        if (method.equals(SHOWN)) {
            watch(extras == null ? null : extras.getBinder(ALIVE));
            KelvpadMusic.pageShown(getContext(), PAGE);
        } else if (method.equals(HIDDEN)) {
            KelvpadMusic.pageHidden(PAGE);
        } else if (method.equals(OPENING)) {
            KelvpadMusic.anotherPageOpens();
        }
        return null;
    }

    // If the 3D menu ever stops without saying goodbye, the music must not go on alone.
    private void watch(IBinder alive) {
        if (alive == null || alive == menu) {
            return;
        }
        menu = alive;
        try {
            alive.linkToDeath(() -> KelvpadMusic.pageHidden(PAGE), 0);
        } catch (RemoteException e) {
            menu = null;
        }
    }

    @Override
    public Cursor query(Uri uri, String[] columns, String where, String[] args, String order) {
        return null;
    }

    @Override
    public String getType(Uri uri) {
        return null;
    }

    @Override
    public Uri insert(Uri uri, ContentValues values) {
        return null;
    }

    @Override
    public int delete(Uri uri, String where, String[] args) {
        return 0;
    }

    @Override
    public int update(Uri uri, ContentValues values, String where, String[] args) {
        return 0;
    }
}
