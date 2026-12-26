/*
 * Kelvpad's game list for one console.
 * Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
 */
package com.swordfish.lemuroid.app.mobile.feature.games

import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import com.swordfish.lemuroid.lib.library.MetaSystemID
import com.swordfish.lemuroid.lib.library.db.RetrogradeDatabase
import com.swordfish.lemuroid.lib.library.db.entity.Game
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.stateIn

class KelvpadGamesViewModel(retrogradeDb: RetrogradeDatabase, metaSystem: MetaSystemID) : ViewModel() {
    class Factory(
        private val retrogradeDb: RetrogradeDatabase,
        private val metaSystem: MetaSystemID,
    ) : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T {
            return KelvpadGamesViewModel(retrogradeDb, metaSystem) as T
        }
    }

    // On the Kelvpad menu, Game Boy and Game Boy Color are one console.
    private val systems =
        when (metaSystem) {
            MetaSystemID.GB -> MetaSystemID.GB.systemIDs + MetaSystemID.GBC.systemIDs
            else -> metaSystem.systemIDs
        }

    /** Null until the list has been read. */
    val games: StateFlow<List<Game>?> =
        retrogradeDb.gameDao()
            .selectAllBySystems(systems.map { it.dbname })
            .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5000), null)
}
