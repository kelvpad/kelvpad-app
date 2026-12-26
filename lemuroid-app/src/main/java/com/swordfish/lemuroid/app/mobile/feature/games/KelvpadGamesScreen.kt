/*
 * Kelvpad's game list for one console, opened from the 3D menu.
 * Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
 *
 * The 3D menu fades to dark and leaves the console at a fixed spot (open_console_spot() in menu.gd). This page starts
 * with a picture of that console at the same spot and the rest rises in around it, so it feels like one screen.
 * Closing plays it backwards and the 3D menu carries on from there.
 */
package com.swordfish.lemuroid.app.mobile.feature.games

import android.text.format.DateUtils
import androidx.activity.compose.BackHandler
import androidx.annotation.DrawableRes
import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.displayCutout
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.ime
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.union
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.GridItemSpan
import androidx.compose.foundation.lazy.grid.LazyGridState
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.lazy.grid.rememberLazyGridState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.KeyboardArrowLeft
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material.icons.outlined.Favorite
import androidx.compose.material.icons.outlined.FavoriteBorder
import androidx.compose.material.icons.outlined.Search
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.painter.Painter
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalFocusManager
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.pluralStringResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.DpOffset
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.unit.times
import coil.compose.AsyncImage
import com.swordfish.lemuroid.BuildConfig
import com.swordfish.lemuroid.R
import com.swordfish.lemuroid.app.mobile.shared.compose.ui.KelvpadColors
import com.swordfish.lemuroid.app.mobile.shared.compose.ui.KelvpadFont
import com.swordfish.lemuroid.app.shared.sound.rememberKelvpadClick
import com.swordfish.lemuroid.lib.library.MetaSystemID
import com.swordfish.lemuroid.lib.library.db.entity.Game
import kotlinx.coroutines.launch
import kotlin.math.absoluteValue

private const val PICTURE_MARGIN = 1.25f // must match kelvpad-home/tools/console_shots.gd
private const val ENTER_MS = 320
private const val EXIT_MS = 220

private enum class GamesTab(val title: Int) {
    ALL(R.string.kelvpad_games_all),
    FAVORITES(R.string.favorites),
    RECENT(R.string.kelvpad_games_recent),
}

/** Where the 3D menu leaves the console. Keep in step with open_console_spot() in menu.gd. */
private class ConsoleSpot(val center: DpOffset, val box: DpSize)

private fun consoleSpot(
    width: Dp,
    height: Dp,
): ConsoleSpot {
    return if (height > width) {
        ConsoleSpot(DpOffset(0.745f * width, 0.31f * width), DpSize(0.42f * width, 0.24f * width))
    } else {
        ConsoleSpot(DpOffset(0.30f * height, 0.36f * height), DpSize(0.44f * height, 0.26f * height))
    }
}

@Composable
fun KelvpadGamesScreen(
    metaSystem: MetaSystemID,
    viewModel: KelvpadGamesViewModel,
    working: Boolean,
    onGameClick: (Game) -> Unit,
    onGameLongClick: (Game) -> Unit,
    onGameFavoriteToggle: (Game, Boolean) -> Unit,
    onChooseFolder: () -> Unit,
    onClose: () -> Unit,
) {
    val games by viewModel.games.collectAsState()
    var tabIndex by rememberSaveable { mutableIntStateOf(0) }
    var searching by rememberSaveable { mutableStateOf(false) }
    var query by rememberSaveable { mutableStateOf("") }
    var entered by rememberSaveable { mutableStateOf(false) }
    val tab = GamesTab.values()[tabIndex]
    val shown = remember(games, tab, searching, query) { filterGames(games.orEmpty(), tab, searching, query) }
    val lastPlayed = remember(games) { games.orEmpty().filter { it.lastPlayedAt != null }.maxByOrNull { it.lastPlayedAt!! } }

    val consolePainter = painterResource(consolePicture(metaSystem))
    val gridState = rememberLazyGridState()
    val scope = rememberCoroutineScope()
    val shownPart = remember { Animatable(if (entered) 1f else 0f) }
    var closing by remember { mutableStateOf(false) }
    val scrolled by remember { derivedStateOf { gridState.isScrolled() } }

    LaunchedEffect(Unit) {
        entered = true
        shownPart.animateTo(1f, tween(ENTER_MS, easing = FastOutSlowInEasing))
    }

    val close: () -> Unit = {
        if (!closing) {
            closing = true
            scope.launch {
                shownPart.animateTo(0f, tween(EXIT_MS, easing = FastOutSlowInEasing))
                onClose()
            }
        }
    }
    val click = rememberKelvpadClick()
    val back: () -> Unit = {
        click()
        if (searching) {
            searching = false
            query = ""
        } else {
            close()
        }
    }
    BackHandler(onBack = back)

    BoxWithConstraints(
        modifier =
            Modifier
                .fillMaxSize()
                .background(KelvpadColors.Dark),
    ) {
        // named here because rows and columns inside may not read the outer box's size
        val screenWidth = maxWidth
        val screenHeight = maxHeight
        val tall = screenHeight > screenWidth
        val spot = consoleSpot(screenWidth, screenHeight)
        val header: @Composable () -> Unit = {
            GamesHeader(
                metaSystem = metaSystem,
                count = games?.size,
                titleSize = if (tall) 0.072f * screenWidth else 0.075f * screenHeight,
            )
        }
        val tabs: @Composable () -> Unit = {
            GamesTabs(tab) {
                click()
                tabIndex = it.ordinal
            }
        }
        val grid: @Composable (Modifier, PaddingValues, (@Composable () -> Unit)?) -> Unit = { modifier, padding, top ->
            GamesGrid(
                modifier = modifier,
                state = gridState,
                padding = padding,
                top = top,
                games = shown,
                consolePainter = consolePainter,
                loaded = games != null,
                lastPlayedId = lastPlayed?.id,
                emptyContent = {
                    EmptyGames(
                        nothingAtAll = games.orEmpty().isEmpty(),
                        working = working,
                        searching = searching,
                        tab = tab,
                        onChooseFolder = onChooseFolder,
                    )
                },
                onGameClick = {
                    click()
                    onGameClick(it)
                },
                onGameLongClick = onGameLongClick,
                onGameFavoriteToggle = { game, isFavorite ->
                    click()
                    onGameFavoriteToggle(game, isFavorite)
                },
            )
        }

        WarmGlow(spot) { shownPart.value }

        // everything but the console rises in and fades
        Box(
            modifier =
                Modifier
                    .fillMaxSize()
                    .graphicsLayer {
                        alpha = shownPart.value
                        translationY = (1f - shownPart.value) * 28.dp.toPx()
                    },
        ) {
            if (tall) {
                Column(modifier = Modifier.fillMaxSize()) {
                    val headerHeight = 0.60f * screenWidth + 24.dp
                    grid(
                        Modifier.weight(1f),
                        PaddingValues(start = 22.dp, end = 22.dp, top = if (searching) 120.dp else 0.dp, bottom = 24.dp),
                        if (searching) {
                            null
                        } else {
                            {
                                Column(modifier = Modifier.height(headerHeight)) {
                                    // the name stands beside the console, on the same middle line
                                    Box(
                                        modifier =
                                            Modifier
                                                // starts below the back button
                                                .padding(top = spot.center.y - 34.dp)
                                                .height(108.dp),
                                        contentAlignment = Alignment.CenterStart,
                                    ) { header() }
                                    Spacer(modifier = Modifier.weight(1f))
                                    tabs()
                                    Spacer(modifier = Modifier.height(12.dp))
                                }
                            }
                        },
                    )
                    AdSpace(height = 104f / 740f * screenWidth, visible = !searching)
                }
            } else {
                Row(modifier = Modifier.fillMaxSize()) {
                    Column(
                        modifier =
                            Modifier
                                .width(0.68f * screenHeight)
                                .fillMaxHeight()
                                .padding(start = 0.10f * screenHeight),
                    ) {
                        Spacer(modifier = Modifier.height(spot.center.y + 0.6f * spot.box.height))
                        header()
                        Spacer(modifier = Modifier.height(18.dp))
                        tabs()
                    }
                    Column(modifier = Modifier.weight(1f)) {
                        grid(
                            Modifier.weight(1f),
                            PaddingValues(start = 12.dp, end = 24.dp, top = 74.dp, bottom = 20.dp),
                            null,
                        )
                        AdSpace(height = 104f / 740f * screenHeight, visible = !searching)
                    }
                }
            }
        }

        ConsolePicture(
            metaSystem = metaSystem,
            spot = spot,
            modifier =
                Modifier.graphicsLayer {
                    // scrolls away with the header, and glides back down when the page closes
                    if (tall) {
                        val offset =
                            if (gridState.firstVisibleItemIndex > 0) {
                                0.60f * size.width / (PICTURE_MARGIN * 0.42f)
                            } else {
                                gridState.firstVisibleItemScrollOffset.toFloat()
                            }
                        translationY = -offset * shownPart.value
                        alpha = if (searching) 1f - shownPart.value else 1f
                    }
                },
        )

        TopButtons(
            modifier = Modifier.graphicsLayer { alpha = shownPart.value },
            tall = tall,
            shade = tall && (searching || scrolled),
            searching = searching,
            query = query,
            onQueryChange = { query = it },
            onBack = back,
            onSearch = {
                click()
                searching = true
            },
        )

        if (working) {
            LinearProgressIndicator(
                modifier =
                    Modifier
                        .fillMaxWidth()
                        .height(2.dp),
                color = KelvpadColors.Ember,
                trackColor = Color.Transparent,
            )
        }
    }
}

private fun LazyGridState.isScrolled() = firstVisibleItemIndex > 0 || firstVisibleItemScrollOffset > 40

private fun filterGames(
    games: List<Game>,
    tab: GamesTab,
    searching: Boolean,
    query: String,
): List<Game> {
    if (searching) {
        return games.filter { it.displayName().contains(query.trim(), ignoreCase = true) }
    }
    return when (tab) {
        GamesTab.ALL -> games
        GamesTab.FAVORITES -> games.filter { it.isFavorite }
        GamesTab.RECENT -> games.filter { it.lastPlayedAt != null }.sortedByDescending { it.lastPlayedAt }
    }
}

@Composable
private fun WarmGlow(
    spot: ConsoleSpot,
    strength: () -> Float,
) {
    Box(
        modifier =
            Modifier
                .fillMaxSize()
                .graphicsLayer { alpha = strength() }
                .drawBehind {
                    val center = Offset(spot.center.x.toPx(), spot.center.y.toPx())
                    val radius = spot.box.width.toPx() * 1.25f
                    drawRect(
                        Brush.radialGradient(
                            0f to Color(0x59B8451A),
                            0.5f to Color(0x247A2A10),
                            1f to Color.Transparent,
                            center = center,
                            radius = radius,
                        ),
                    )
                },
    )
}

@Composable
private fun ConsolePicture(
    metaSystem: MetaSystemID,
    spot: ConsoleSpot,
    modifier: Modifier,
) {
    val width = PICTURE_MARGIN * spot.box.width
    val height = PICTURE_MARGIN * spot.box.height
    Image(
        painter = painterResource(consolePicture(metaSystem)),
        contentDescription = null,
        contentScale = ContentScale.Fit,
        modifier =
            Modifier
                .offset(spot.center.x - width / 2, spot.center.y - height / 2)
                .size(width, height)
                .then(modifier),
    )
}

@Composable
private fun GamesHeader(
    metaSystem: MetaSystemID,
    count: Int?,
    titleSize: Dp,
) {
    // sized from the screen, not the phone's text size, so it never runs into the console
    val size = with(LocalDensity.current) { titleSize.toSp() }
    Column {
        consoleName(metaSystem).forEach { line ->
            Text(
                text = line.uppercase(),
                color = Color.White,
                fontFamily = KelvpadFont,
                fontWeight = FontWeight.Light,
                fontSize = size,
                lineHeight = size * 1.25f,
                letterSpacing = size * 0.14f,
                maxLines = 1,
                softWrap = false,
            )
        }
        Text(
            modifier = Modifier.padding(top = 6.dp),
            text = if (count == null) "" else pluralStringResource(R.plurals.kelvpad_games_count, count, count),
            color = Color.White.copy(alpha = 0.6f),
            fontFamily = KelvpadFont,
            fontWeight = FontWeight.Medium,
            fontSize = 13.sp,
        )
    }
}

@Composable
private fun GamesTabs(
    selected: GamesTab,
    onSelect: (GamesTab) -> Unit,
) {
    Row(horizontalArrangement = Arrangement.spacedBy(22.dp)) {
        GamesTab.values().forEach { tab ->
            val isSelected = tab == selected
            Column(
                modifier =
                    Modifier
                        .height(48.dp)
                        .clickable(
                            interactionSource = remember { MutableInteractionSource() },
                            indication = null,
                            role = Role.Tab,
                        ) { onSelect(tab) }
                        .semantics { this.selected = isSelected },
                verticalArrangement = Arrangement.Center,
            ) {
                Text(
                    text = stringResource(tab.title),
                    color = Color.White.copy(alpha = if (isSelected) 1f else 0.55f),
                    fontFamily = KelvpadFont,
                    fontWeight = FontWeight.Medium,
                    fontSize = 15.sp,
                    maxLines = 1,
                )
                Box(
                    modifier =
                        Modifier
                            .padding(top = 8.dp)
                            .size(18.dp, 2.dp)
                            .background(if (isSelected) KelvpadColors.Ember else Color.Transparent),
                )
            }
        }
    }
}

@Composable
private fun GamesGrid(
    modifier: Modifier,
    state: LazyGridState,
    padding: PaddingValues,
    top: (@Composable () -> Unit)?,
    games: List<Game>,
    consolePainter: Painter,
    loaded: Boolean,
    lastPlayedId: Int?,
    emptyContent: @Composable () -> Unit,
    onGameClick: (Game) -> Unit,
    onGameLongClick: (Game) -> Unit,
    onGameFavoriteToggle: (Game, Boolean) -> Unit,
) {
    LazyVerticalGrid(
        modifier = modifier.fillMaxWidth(),
        state = state,
        // two across on a phone held upright, more when there is room
        columns = GridCells.Adaptive(minSize = 150.dp),
        contentPadding = padding,
        horizontalArrangement = Arrangement.spacedBy(16.dp),
        verticalArrangement = Arrangement.spacedBy(18.dp),
    ) {
        if (top != null) {
            item(key = "top", span = { GridItemSpan(maxLineSpan) }) { top() }
        }
        if (loaded && games.isEmpty()) {
            item(key = "empty", span = { GridItemSpan(maxLineSpan) }) { emptyContent() }
        }
        items(games, key = { it.id }) { game ->
            GameTile(
                modifier = Modifier.animateItem(),
                game = game,
                consolePainter = consolePainter,
                isLastPlayed = game.id == lastPlayedId,
                onClick = { onGameClick(game) },
                onLongClick = { onGameLongClick(game) },
                onFavoriteToggle = { onGameFavoriteToggle(game, !game.isFavorite) },
            )
        }
    }
}

@OptIn(ExperimentalFoundationApi::class)
@Composable
private fun GameTile(
    modifier: Modifier,
    game: Game,
    consolePainter: Painter,
    isLastPlayed: Boolean,
    onClick: () -> Unit,
    onLongClick: () -> Unit,
    onFavoriteToggle: () -> Unit,
) {
    Column(modifier = modifier) {
        val shape = RoundedCornerShape(12.dp)
        Box(
            modifier =
                Modifier
                    .fillMaxWidth()
                    .aspectRatio(4f / 3f)
                    .clip(shape)
                    .background(Brush.linearGradient(tileColors(game)))
                    .border(1.dp, Color.White.copy(alpha = 0.10f), shape)
                    .combinedClickable(onClick = onClick, onLongClick = onLongClick),
            contentAlignment = Alignment.Center,
        ) {
            val cover = game.displayCoverUrl()
            var coverFailed by remember(cover) { mutableStateOf(false) }
            if (cover == null || coverFailed) {
                // no cover known for this game (fan-made ones, for example): show its console
                Image(
                    painter = consolePainter,
                    contentDescription = null,
                    contentScale = ContentScale.Fit,
                    modifier =
                        Modifier
                            .fillMaxSize()
                            .padding(horizontal = 6.dp),
                )
            } else {
                // Covers come in many shapes: show the whole cover, and fill the sides with a dim copy of it.
                AsyncImage(
                    model = cover,
                    contentDescription = null,
                    contentScale = ContentScale.Crop,
                    modifier =
                        Modifier
                            .fillMaxSize()
                            .alpha(0.28f),
                )
                AsyncImage(
                    model = cover,
                    contentDescription = null,
                    contentScale = ContentScale.Fit,
                    onError = { coverFailed = true },
                    modifier = Modifier.fillMaxSize(),
                )
            }
        }
        // the whole width and as many lines as it needs, so names are not cut off
        Text(
            modifier = Modifier.padding(start = 2.dp, top = 8.dp),
            text = shortName(game),
            color = Color.White,
            fontFamily = KelvpadFont,
            fontWeight = FontWeight.Medium,
            fontSize = 14.sp,
            lineHeight = 18.sp,
            letterSpacing = 0.sp,
            maxLines = 5,
            overflow = TextOverflow.Ellipsis,
        )
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                modifier =
                    Modifier
                        .weight(1f)
                        .padding(start = 2.dp),
                text = playedText(game, isLastPlayed),
                color = if (isLastPlayed) KelvpadColors.SoftEmber else Color.White.copy(alpha = 0.55f),
                fontFamily = KelvpadFont,
                fontWeight = FontWeight.Medium,
                fontSize = 12.sp,
                letterSpacing = 0.sp,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            Box(
                modifier =
                    Modifier
                        .size(44.dp)
                        .clip(CircleShape)
                        .clickable(onClick = onFavoriteToggle),
                contentAlignment = Alignment.Center,
            ) {
                Icon(
                    imageVector = if (game.isFavorite) Icons.Outlined.Favorite else Icons.Outlined.FavoriteBorder,
                    contentDescription =
                        stringResource(
                            if (game.isFavorite) {
                                R.string.game_context_menu_remove_from_favorites
                            } else {
                                R.string.game_context_menu_add_to_favorites
                            },
                        ),
                    tint = if (game.isFavorite) KelvpadColors.Ember else Color.White.copy(alpha = 0.55f),
                    modifier = Modifier.size(20.dp),
                )
            }
        }
    }
}

@Composable
private fun playedText(
    game: Game,
    isLastPlayed: Boolean,
): String {
    val at = game.lastPlayedAt ?: return stringResource(R.string.kelvpad_games_not_played)
    if (isLastPlayed) {
        return stringResource(R.string.kelvpad_games_last_played)
    }
    return DateUtils.getRelativeTimeSpanString(at, System.currentTimeMillis(), DateUtils.MINUTE_IN_MILLIS).toString()
}

/** The name without the "(USA)" and "[!]" parts that game files often carry, and with spaces for underscores. */
private fun shortName(game: Game): String {
    val name = game.customName ?: game.title.replace('_', ' ')
    return name.replace(Regex("\\s*[(\\[][^)\\]]*[)\\]]"), "").trim().ifBlank { name }
}

/** A calm dark color of its own for every game without a cover. */
private fun tileColors(game: Game): List<Color> {
    val hue = (game.title.hashCode() % 360).absoluteValue.toFloat()
    return listOf(Color.hsv(hue, 0.42f, 0.34f), Color.hsv(hue, 0.55f, 0.14f))
}

@Composable
private fun EmptyGames(
    nothingAtAll: Boolean,
    working: Boolean,
    searching: Boolean,
    tab: GamesTab,
    onChooseFolder: () -> Unit,
) {
    val message =
        when {
            nothingAtAll && working -> R.string.kelvpad_games_looking
            nothingAtAll -> R.string.kelvpad_games_empty
            searching -> R.string.kelvpad_games_nothing_found
            tab == GamesTab.FAVORITES -> R.string.kelvpad_games_no_favorites
            else -> R.string.kelvpad_games_no_recent
        }
    Column(
        modifier =
            Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp, vertical = 44.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Text(
            text = stringResource(message),
            color = Color.White.copy(alpha = 0.7f),
            fontFamily = KelvpadFont,
            fontWeight = FontWeight.Medium,
            fontSize = 15.sp,
            lineHeight = 23.sp,
            textAlign = TextAlign.Center,
        )
        if (nothingAtAll && !working) {
            Box(
                modifier =
                    Modifier
                        .padding(top = 26.dp)
                        .height(50.dp)
                        .clip(CircleShape)
                        .background(Color.White)
                        .clickable(role = Role.Button, onClick = onChooseFolder)
                        .padding(horizontal = 28.dp),
                contentAlignment = Alignment.Center,
            ) {
                Text(
                    text = stringResource(R.string.kelvpad_games_choose_folder),
                    color = Color(0xFF14161C),
                    fontFamily = KelvpadFont,
                    fontWeight = FontWeight.Medium,
                    fontSize = 14.sp,
                )
            }
        }
    }
}

@Composable
private fun TopButtons(
    modifier: Modifier,
    tall: Boolean,
    shade: Boolean,
    searching: Boolean,
    query: String,
    onQueryChange: (String) -> Unit,
    onBack: () -> Unit,
    onSearch: () -> Unit,
) {
    val cutout = WindowInsets.displayCutout.asPaddingValues()
    val shadeBrush =
        Brush.verticalGradient(
            0f to KelvpadColors.Dark,
            0.65f to KelvpadColors.Dark.copy(alpha = 0.9f),
            1f to Color.Transparent,
        )
    Box(
        modifier =
            modifier
                .fillMaxWidth()
                .then(if (shade) Modifier.background(shadeBrush) else Modifier)
                .padding(
                    start = 18.dp,
                    end = 18.dp,
                    top = maxOf(if (tall) 34.dp else 16.dp, cutout.calculateTopPadding()),
                    bottom = 22.dp,
                ),
    ) {
        RoundButton(
            modifier = Modifier.align(Alignment.CenterStart),
            icon = Icons.AutoMirrored.Rounded.KeyboardArrowLeft,
            description = R.string.back,
            onClick = onBack,
        )
        if (searching) {
            SearchField(
                modifier =
                    Modifier
                        .align(Alignment.Center)
                        .fillMaxWidth()
                        .padding(start = 52.dp),
                query = query,
                onQueryChange = onQueryChange,
            )
        } else {
            RoundButton(
                modifier = Modifier.align(Alignment.CenterEnd),
                icon = Icons.Outlined.Search,
                description = R.string.title_search,
                onClick = onSearch,
            )
        }
    }
}

@Composable
private fun RoundButton(
    modifier: Modifier,
    icon: ImageVector,
    description: Int,
    onClick: () -> Unit,
) {
    Box(
        modifier =
            modifier
                .size(42.dp)
                .clip(CircleShape)
                .background(Color(0x99121420))
                .border(1.dp, Color.White.copy(alpha = 0.17f), CircleShape)
                .clickable(role = Role.Button, onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        Icon(icon, stringResource(description), tint = Color.White, modifier = Modifier.size(22.dp))
    }
}

@Composable
private fun SearchField(
    modifier: Modifier,
    query: String,
    onQueryChange: (String) -> Unit,
) {
    val focus = remember { FocusRequester() }
    val focusManager = LocalFocusManager.current
    LaunchedEffect(Unit) { focus.requestFocus() }
    BasicTextField(
        value = query,
        onValueChange = onQueryChange,
        singleLine = true,
        cursorBrush = SolidColor(KelvpadColors.Ember),
        textStyle =
            TextStyle(
                color = Color.White,
                fontFamily = KelvpadFont,
                fontWeight = FontWeight.Medium,
                fontSize = 15.sp,
            ),
        keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
        keyboardActions = KeyboardActions(onSearch = { focusManager.clearFocus() }),
        modifier = modifier.focusRequester(focus),
        decorationBox = { field ->
            Row(
                modifier =
                    Modifier
                        .height(42.dp)
                        .clip(CircleShape)
                        .background(KelvpadColors.Panel)
                        .padding(start = 18.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Box(modifier = Modifier.weight(1f)) {
                    if (query.isEmpty()) {
                        Text(
                            text = stringResource(R.string.kelvpad_games_search_hint),
                            color = Color.White.copy(alpha = 0.45f),
                            fontFamily = KelvpadFont,
                            fontWeight = FontWeight.Medium,
                            fontSize = 15.sp,
                        )
                    }
                    field()
                }
                if (query.isNotEmpty()) {
                    Box(
                        modifier =
                            Modifier
                                .size(42.dp)
                                .clickable { onQueryChange("") },
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            Icons.Outlined.Close,
                            stringResource(R.string.kelvpad_games_clear),
                            tint = Color.White.copy(alpha = 0.7f),
                            modifier = Modifier.size(18.dp),
                        )
                    }
                }
            }
        },
    )
}

/** Test builds show where the ad banner will go. Other builds leave nothing there until AdManager exists. */
@Composable
private fun AdSpace(
    height: Dp,
    visible: Boolean,
) {
    val insets = WindowInsets.navigationBars.union(WindowInsets.ime).asPaddingValues()
    val below = insets.calculateBottomPadding()
    if (BuildConfig.DEBUG && visible) {
        Box(
            modifier =
                Modifier
                    .fillMaxWidth()
                    .background(KelvpadColors.Panel)
                    .padding(bottom = below)
                    .height(height),
            contentAlignment = Alignment.Center,
        ) {
            Text(
                text = "Space for the ad",
                color = Color.White.copy(alpha = 0.35f),
                fontFamily = KelvpadFont,
                fontWeight = FontWeight.Medium,
                fontSize = 12.sp,
            )
        }
    } else {
        Spacer(modifier = Modifier.height(below))
    }
}

/** The names from the 3D menu (systems.gd), split over two lines so they fit beside the console. */
private fun consoleName(metaSystem: MetaSystemID): List<String> =
    when (metaSystem) {
        MetaSystemID.NES -> listOf("NES")
        MetaSystemID.SNES -> listOf("SNES")
        MetaSystemID.N64 -> listOf("N64")
        MetaSystemID.PSX -> listOf("PS1")
        MetaSystemID.PSP -> listOf("PSP")
        MetaSystemID.GB -> listOf("Game", "Boy")
        MetaSystemID.GBA -> listOf("GBA")
        MetaSystemID.NDS -> listOf("DS")
        MetaSystemID.ATARI2600 -> listOf("Atari", "2600")
        MetaSystemID.ATARI7800 -> listOf("Atari", "7800")
        MetaSystemID.LYNX -> listOf("Lynx")
        MetaSystemID.PC_ENGINE -> listOf("PC", "Engine")
        MetaSystemID.NGP -> listOf("Neo Geo", "Pocket")
        MetaSystemID.WS -> listOf("Wonder", "Swan")
        else -> listOf(metaSystem.name)
    }

@DrawableRes
private fun consolePicture(metaSystem: MetaSystemID): Int =
    when (metaSystem) {
        MetaSystemID.NES -> R.drawable.kelvpad_console_nes
        MetaSystemID.SNES -> R.drawable.kelvpad_console_snes
        MetaSystemID.N64 -> R.drawable.kelvpad_console_n64
        MetaSystemID.PSX -> R.drawable.kelvpad_console_psx
        MetaSystemID.PSP -> R.drawable.kelvpad_console_psp
        MetaSystemID.GB -> R.drawable.kelvpad_console_gb
        MetaSystemID.GBA -> R.drawable.kelvpad_console_gba
        MetaSystemID.NDS -> R.drawable.kelvpad_console_nds
        MetaSystemID.ATARI2600 -> R.drawable.kelvpad_console_atari2600
        MetaSystemID.ATARI7800 -> R.drawable.kelvpad_console_atari7800
        MetaSystemID.LYNX -> R.drawable.kelvpad_console_lynx
        MetaSystemID.PC_ENGINE -> R.drawable.kelvpad_console_pce
        MetaSystemID.NGP -> R.drawable.kelvpad_console_ngp
        MetaSystemID.WS -> R.drawable.kelvpad_console_ws
        else -> metaSystem.imageResId
    }
