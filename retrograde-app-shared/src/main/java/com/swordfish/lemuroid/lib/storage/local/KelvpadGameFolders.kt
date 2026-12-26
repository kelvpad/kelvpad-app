/*
 * The folders the user keeps games in. Lemuroid knew only one, so choosing another made the first one's games vanish.
 * Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
 */
package com.swordfish.lemuroid.lib.storage.local

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.provider.DocumentsContract
import com.swordfish.lemuroid.lib.R
import com.swordfish.lemuroid.lib.preferences.SharedPreferencesHelper

object KelvpadGameFolders {
    private const val ALL_FOLDERS = "kelvpad_game_folders"

    fun list(context: Context): List<String> {
        val preferences = SharedPreferencesHelper.getLegacySharedPreferences(context)
        val latest = preferences.getString(latestKey(context), null)?.takeIf { it.isNotEmpty() }
        val all = preferences.getStringSet(ALL_FOLDERS, null).orEmpty()
        return (all + listOfNotNull(latest)).toSet().sorted()
    }

    /** Adds a folder and keeps the others. A folder inside another one is already covered by it. */
    fun add(
        context: Context,
        folder: Uri,
    ) {
        // Also for a folder chosen before: after a reinstall Android may have dropped the permission.
        context.contentResolver.takePersistableUriPermission(folder, Intent.FLAG_GRANT_READ_URI_PERMISSION)

        val known = list(context).map { Uri.parse(it) }
        if (known.any { it != folder && covers(it, folder) && canRead(context, it) }) {
            return
        }

        val kept = known.filterNot { covers(folder, it) } + folder
        SharedPreferencesHelper.getLegacySharedPreferences(context).edit()
            .putStringSet(ALL_FOLDERS, kept.map { it.toString() }.toSet())
            .putString(latestKey(context), folder.toString())
            .apply()
    }

    /** Forgets every folder. The files themselves are not touched. */
    fun forgetAll(context: Context) {
        list(context).forEach {
            runCatching {
                context.contentResolver.releasePersistableUriPermission(
                    Uri.parse(it),
                    Intent.FLAG_GRANT_READ_URI_PERMISSION,
                )
            }
        }
        SharedPreferencesHelper.getLegacySharedPreferences(context).edit()
            .remove(ALL_FOLDERS)
            .remove(latestKey(context))
            .apply()
    }

    private fun canRead(
        context: Context,
        folder: Uri,
    ) = context.contentResolver.persistedUriPermissions.any { it.isReadPermission && it.uri == folder }

    // Document ids look like "primary:Games/GBA"; a whole drive is "primary:".
    private fun covers(
        outer: Uri,
        inner: Uri,
    ): Boolean {
        if (outer == inner) return true
        if (outer.authority != inner.authority) return false
        return runCatching {
            val start = DocumentsContract.getTreeDocumentId(outer)
            val prefix = if (start.endsWith(":") || start.endsWith("/")) start else "$start/"
            DocumentsContract.getTreeDocumentId(inner).startsWith(prefix)
        }.getOrDefault(false)
    }

    private fun latestKey(context: Context) = context.getString(R.string.pref_key_extenral_folder)
}
