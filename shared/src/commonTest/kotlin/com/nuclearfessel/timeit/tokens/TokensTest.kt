package com.nuclearfessel.timeit.tokens

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** Spot checks against the values the shipping Flutter design system uses. */
class TokensTest {
    @Test
    fun semanticColorsMatchFlutterLightAndDark() {
        val l = TimeItColors.light
        val d = TimeItColors.dark
        assertEquals(0xFFF7F6F3L, l.colorBg)
        assertEquals(0xFF0B0B0CL, d.colorBg)
        assertEquals(0xFFFFFFFFL, l.colorSurface)
        assertEquals(0xFF161618L, d.colorSurface)
        assertEquals(0xFF161618L, l.colorFg)
        assertEquals(0xFFF4F4F5L, d.colorFg)
        assertEquals(0xFFAF4D00L, l.colorAccent)
        assertEquals(0xFFAF4D00L, d.colorAccent)
        assertEquals(0xFF009E73L, l.colorPhaseStandby)
        assertEquals(0xFF0072B2L, l.colorPhaseRest)
        assertEquals(0x8A000000L, l.colorScrim) // #0000008A, alpha first
        assertEquals(0x8A000000L, d.colorScrim)
    }

    @Test
    fun dimensionsAndTypeMatchFlutter() {
        assertEquals(4.0, TimeItPrimitive.space1)
        assertEquals(16.0, TimeItPrimitive.space4)
        assertEquals(8.0, TimeItPrimitive.radiusMd)
        assertEquals(56.0, TimeItComponent.appBarHeight)
        assertEquals("Hepta Slab", TimeItFonts.fontFamilyDisplay)
        assertEquals("Plus Jakarta Sans", TimeItFonts.fontFamilyBody)
        val digits = TimeItTextStyles.digits
        assertEquals(TimeItFontFamily.Display, digits.family)
        assertEquals(72.0, digits.size)
        assertEquals(600, digits.weight)
        assertTrue(digits.tabularFigures)
    }
}
