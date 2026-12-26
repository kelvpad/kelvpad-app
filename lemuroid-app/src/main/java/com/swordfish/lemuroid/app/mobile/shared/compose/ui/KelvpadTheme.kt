/*
 * Kelvpad's look: near black, thin wide lettering, one ember-orange accent.
 * Copyright (C) 2026 Maplehaven Studio. GPL v3 (see COPYING).
 */
package com.swordfish.lemuroid.app.mobile.shared.compose.ui

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import com.swordfish.lemuroid.R

object KelvpadColors {
    // The 3D menu fades to the same color (DARK in menu_backdrop.gd), so the two pages blend.
    val Dark = Color(0xFF06070B)
    val Panel = Color(0xFF1A1C25)
    val Ember = Color(0xFFFF8A4D)
    val SoftEmber = Color(0xFFFFB88A)
}

val KelvpadFont =
    FontFamily(
        Font(R.font.montserrat_light, FontWeight.Light),
        Font(R.font.montserrat_medium, FontWeight.Medium),
    )

private val KelvpadColorScheme =
    darkColorScheme(
        primary = KelvpadColors.Ember,
        onPrimary = Color(0xFF2B1206),
        primaryContainer = Color(0xFF4A2412),
        onPrimaryContainer = KelvpadColors.SoftEmber,
        secondary = KelvpadColors.SoftEmber,
        onSecondary = Color(0xFF2B1206),
        secondaryContainer = Color(0xFF33231C),
        onSecondaryContainer = KelvpadColors.SoftEmber,
        tertiary = KelvpadColors.SoftEmber,
        background = KelvpadColors.Dark,
        onBackground = Color.White,
        surface = KelvpadColors.Dark,
        onSurface = Color.White,
        surfaceVariant = KelvpadColors.Panel,
        onSurfaceVariant = Color(0xFFB4B5BC),
        surfaceContainerLowest = KelvpadColors.Dark,
        surfaceContainerLow = Color(0xFF12141B),
        surfaceContainer = Color(0xFF12141B),
        surfaceContainerHigh = KelvpadColors.Panel,
        surfaceContainerHighest = Color(0xFF23262F),
        outline = Color(0xFF6B6D76),
        outlineVariant = Color(0xFF2C2F39),
    )

private val KelvpadTypography =
    Typography().run {
        Typography(
            displayLarge = displayLarge.copy(fontFamily = KelvpadFont),
            displayMedium = displayMedium.copy(fontFamily = KelvpadFont),
            displaySmall = displaySmall.copy(fontFamily = KelvpadFont),
            headlineLarge = headlineLarge.copy(fontFamily = KelvpadFont),
            headlineMedium = headlineMedium.copy(fontFamily = KelvpadFont),
            headlineSmall = headlineSmall.copy(fontFamily = KelvpadFont),
            titleLarge = titleLarge.copy(fontFamily = KelvpadFont),
            titleMedium = titleMedium.copy(fontFamily = KelvpadFont),
            titleSmall = titleSmall.copy(fontFamily = KelvpadFont),
            bodyLarge = bodyLarge.copy(fontFamily = KelvpadFont, fontWeight = FontWeight.Medium),
            bodyMedium = bodyMedium.copy(fontFamily = KelvpadFont, fontWeight = FontWeight.Medium),
            bodySmall = bodySmall.copy(fontFamily = KelvpadFont, fontWeight = FontWeight.Medium),
            labelLarge = labelLarge.copy(fontFamily = KelvpadFont),
            labelMedium = labelMedium.copy(fontFamily = KelvpadFont),
            labelSmall = labelSmall.copy(fontFamily = KelvpadFont),
        )
    }

@Composable
fun KelvpadTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = KelvpadColorScheme, typography = KelvpadTypography, content = content)
}
