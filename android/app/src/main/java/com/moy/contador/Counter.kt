package com.moy.contador

import android.content.SharedPreferences
import kotlin.math.abs
import kotlin.math.ceil
import kotlin.math.max
import kotlin.math.min

/**
 * The tally: one count per swipe, kept across launches.
 *
 * Next to it runs a budget of swipes that wears down as the tally is used.
 * It starts at [SWIPES_PER_DIVISOR_STEP] for each unit of the divisor, which
 * is [INITIAL_DIVISOR] on every reset, and every swipe, in any direction,
 * takes one from it, plus one more for every five swipes. The divisor is
 * what is left of the budget in units of [SWIPES_PER_DIVISOR_STEP], never
 * below one, and the distance of the tally from its start divided by it is
 * the [factor].
 */
class Counter(private val prefs: SharedPreferences) {
    var count = prefs.getInt(COUNT, INITIAL_VALUE)
        private set

    /** The budget of swipes at the last reset or change of the divisor. */
    private var budget = prefs.getInt(BUDGET, INITIAL_DIVISOR * SWIPES_PER_DIVISOR_STEP)

    /** Swipes made since then. */
    private var swipes = prefs.getInt(SWIPES, 0)

    /**
     * The budget as last painted on its badge: the badge does not follow
     * the budget, it is repainted only on request.
     */
    var shownSwipesLeft = prefs.getInt(SHOWN, INITIAL_DIVISOR * SWIPES_PER_DIVISOR_STEP)
        private set

    /** Counts above (positive) or below (negative) the starting value. */
    val offset get() = count - INITIAL_VALUE

    /** What is left of the budget: every five swipes weigh as six. */
    val swipesLeft get() = max(budget - swipes - swipes / 5, 0)

    val divisor get() = max((swipesLeft + SWIPES_PER_DIVISOR_STEP - 1) / SWIPES_PER_DIVISOR_STEP, 1)

    /**
     * The offset over the divisor, rounded to the nearest whole number,
     * with an exact half going towards zero: 0.6 is 1 and 0.5 is 0.
     */
    val factor: Int
        get() {
            val magnitude = ceil(abs(offset).toDouble() / divisor - 0.5).toInt()
            return if (offset < 0) -magnitude else magnitude
        }

    /**
     * Takes one swipe: it moves the tally by [delta], which may be zero,
     * and always spends budget.
     */
    fun step(delta: Int) {
        count = min(9999, max(0, count + delta))
        if (swipesLeft > 0) swipes += 1
        save()
    }

    fun reset() {
        count = INITIAL_VALUE
        setDivisor(INITIAL_DIVISOR)
    }

    /**
     * Puts the divisor at a value of the user's choice, leaving the tally
     * alone. The budget of swipes starts over from it.
     */
    fun setDivisor(value: Int) {
        budget = max(value, 1) * SWIPES_PER_DIVISOR_STEP
        swipes = 0
        save()
    }

    fun repaintSwipesLeft() {
        shownSwipesLeft = swipesLeft
        save()
    }

    private fun save() {
        prefs.edit().putInt(COUNT, count).putInt(BUDGET, budget).putInt(SWIPES, swipes)
            .putInt(SHOWN, shownSwipesLeft).apply()
    }

    companion object {
        const val INITIAL_VALUE = 1830
        const val INITIAL_DIVISOR = 6
        const val SWIPES_PER_DIVISOR_STEP = 52
        private const val COUNT = "count"
        private const val BUDGET = "budget"
        private const val SWIPES = "swipes"
        private const val SHOWN = "shownSwipesLeft"
    }
}
