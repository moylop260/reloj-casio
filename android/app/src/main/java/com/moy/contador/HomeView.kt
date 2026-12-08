package com.moy.contador

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.os.Build
import android.view.HapticFeedbackConstants
import android.view.MotionEvent
import android.view.View
import java.io.File
import java.util.Calendar
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sin

/**
 * The only screen of the app: a home-screen picture with a few icons of its
 * own in its empty bottom row, one of which shows the counter, badges on two
 * dock icons and a few dock icons as controls. Swipes drive the counter.
 */
@SuppressLint("ViewConstructor")
class HomeView(
    context: Context,
    private val counter: Counter,
    private val pickedBackground: File,
) : View(context) {
    var onOpenPhone: () -> Unit = {}
    var onPickBackground: () -> Unit = {}
    var onEditDivisor: () -> Unit = {}

    private var background: Bitmap? = null
    private var showingAlarms = false

    private val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
    private val box = RectF()
    private val condensed = Typeface.create("sans-serif-condensed", Typeface.BOLD)
    private val regular = Typeface.create("sans-serif", Typeface.NORMAL)
    private val medium = Typeface.create("sans-serif-medium", Typeface.NORMAL)

    init {
        reloadBackground()
    }

    /** The picked picture if there is one, else the bundled one, else none. */
    fun reloadBackground() {
        background = BitmapFactory.decodeFile(pickedBackground.path)
            ?: runCatching { context.assets.open("background.jpg").use(BitmapFactory::decodeStream) }.getOrNull()
        invalidate()
    }

    fun setDivisor(value: Int) {
        counter.setDivisor(value)
        invalidate()
    }

    // MARK: Geometry

    /** Width over height of the picture; a tall phone when there is none. */
    private val pictureRatio get() = background?.let { it.width.toFloat() / it.height } ?: (1080f / 2340f)

    // The picture is scaled to fill the view and centred.
    private val scale get() = max(width.toFloat(), height * pictureRatio)
    private val pictureHeight get() = scale / pictureRatio
    private val left get() = (width - scale) / 2
    private val top get() = (height - pictureHeight) / 2
    private val side get() = scale * ICON_SIDE

    private fun rowX(slot: Int) = left + scale * ROW_X[slot]
    private val rowY get() = top + pictureHeight * ROW_Y
    private fun dockX(column: Int) = left + scale * DOCK_X[column]
    private val dockY get() = top + pictureHeight * DOCK_Y

    // MARK: Drawing

    override fun onDraw(canvas: Canvas) {
        canvas.drawColor(Color.BLACK)
        if (showingAlarms) {
            val big = min(width, height) * 0.9f
            drawTile(canvas, width / 2f, height / 2f, big, LCD, LCD)
            drawAlarms(canvas, width / 2f, height / 2f, big)
            return
        }
        background?.let {
            box.set(left, top, left + scale, top + pictureHeight)
            paint.reset()
            paint.flags = Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG
            canvas.drawBitmap(it, null, box, paint)
        }
        drawClockIcon(canvas, rowX(0), rowY, side)
        drawTile(canvas, rowX(1), rowY, side, LCD, LCD)
        drawThermometer(canvas, rowX(1), rowY, side)
        drawMood(canvas, rowX(2), rowY, side)
        val labelY = top + pictureHeight * ROW_LABEL_Y
        drawLabel(canvas, "Alarm", rowX(0), labelY)
        drawLabel(canvas, "Temp", rowX(1), labelY)
        drawLabel(canvas, "Ánimo", rowX(2), labelY)
        // Phone leaves for the dialer and the last icon picks another
        // background picture: both are marked by a soft shadow.
        drawDockMark(canvas, dockX(0))
        drawDockMark(canvas, dockX(DOCK_X.lastIndex))
        drawBadge(canvas, counter.shownSwipesLeft.toString(), dockX(1), dockY)
        drawBadge(canvas, counter.divisor.toString(), dockX(2), dockY)
        // The clock icon shows the time of day: keep its seconds hand moving.
        postInvalidateDelayed(1000)
    }

    private fun fill(color: Int): Paint {
        paint.reset()
        paint.flags = Paint.ANTI_ALIAS_FLAG
        paint.style = Paint.Style.FILL
        paint.color = color
        return paint
    }

    private fun text(color: Int, size: Float, face: Typeface): Paint {
        fill(color)
        paint.textAlign = Paint.Align.CENTER
        paint.textSize = size
        paint.typeface = face
        return paint
    }

    /** Draws [text] centred on a point, shrunk if needed to fit [maxWidth]. */
    private fun drawCentred(canvas: Canvas, text: String, x: Float, y: Float, p: Paint, maxWidth: Float = Float.MAX_VALUE) {
        val wide = p.measureText(text)
        if (wide > maxWidth) p.textSize *= maxWidth / wide
        canvas.drawText(text, x, y - (p.ascent() + p.descent()) / 2, p)
    }

    /** The rounded square of a home-screen icon, shaded from top to bottom. */
    private fun drawTile(canvas: Canvas, cx: Float, cy: Float, side: Float, from: Int, to: Int) {
        box.set(cx - side / 2, cy - side / 2, cx + side / 2, cy + side / 2)
        fill(from)
        if (from != to) paint.shader = LinearGradient(0f, box.top, 0f, box.bottom, from, to, Shader.TileMode.CLAMP)
        canvas.drawRoundRect(box, side * CORNER, side * CORNER, paint)
    }

    /** A name under an icon, in the style of the home-screen labels. */
    private fun drawLabel(canvas: Canvas, name: String, x: Float, y: Float) {
        val p = text(Color.WHITE, scale * 0.0315f, regular)
        p.setShadowLayer(4f, 0f, 0f, 0x59000000)
        drawCentred(canvas, name, x, y, p)
    }

    /** A soft shadow hugging the edge of a dock icon that does something. */
    private fun drawDockMark(canvas: Canvas, cx: Float) {
        val d = resources.displayMetrics.density
        for ((grow, alpha) in listOf(0f to 110, 2f to 60, 4f to 25)) {
            val half = side / 2 + grow * d
            box.set(cx - half, dockY - half, cx + half, dockY + half)
            fill(Color.argb(alpha, 0, 0, 0))
            paint.style = Paint.Style.STROKE
            paint.strokeWidth = 2.5f * d
            canvas.drawRoundRect(box, side * DOCK_CORNER + grow * d, side * DOCK_CORNER + grow * d, paint)
        }
    }

    /**
     * A red badge on the icon centred at a point, like the ones of unread
     * messages. It keeps its right edge and grows to the left.
     */
    private fun drawBadge(canvas: Canvas, value: String, iconX: Float, iconY: Float) {
        val high = scale * 0.0606f
        val p = text(Color.WHITE, scale * 0.0405f, regular)
        val wide = max(scale * 0.0735f, p.measureText(value) + scale * 0.025f)
        val right = iconX + side * 0.6f
        val cy = iconY - side * 0.42f
        box.set(right - wide, cy - high / 2, right, cy + high / 2)
        canvas.drawRoundRect(box, high / 2, high / 2, fill(BADGE))
        drawCentred(canvas, value, right - wide / 2, cy, text(Color.WHITE, scale * 0.0405f, regular))
    }

    /**
     * A home-screen clock icon in the usual style: a white dial on black
     * that shows the time of day, with a thin red seconds hand.
     */
    private fun drawClockIcon(canvas: Canvas, cx: Float, cy: Float, side: Float) {
        drawTile(canvas, cx, cy, side, Color.BLACK, Color.BLACK)
        canvas.drawCircle(cx, cy, side * 0.42f, fill(Color.WHITE))
        for (hour in 1..12) {
            val angle = Math.toRadians(hour * 30.0 - 90)
            drawCentred(canvas, hour.toString(), cx + side * 0.33f * cos(angle).toFloat(),
                cy + side * 0.33f * sin(angle).toFloat(), text(Color.BLACK, side * 0.105f, medium))
        }
        val now = Calendar.getInstance()
        val seconds = now.get(Calendar.SECOND).toFloat()
        val minutes = now.get(Calendar.MINUTE) + seconds / 60
        val hours = now.get(Calendar.HOUR) + minutes / 60
        fun hand(turns: Float, length: Float, width: Float, color: Int) {
            canvas.save()
            canvas.rotate(turns * 360, cx, cy)
            box.set(cx - side * width / 2, cy - side * length, cx + side * width / 2, cy)
            canvas.drawRoundRect(box, side * width / 2, side * width / 2, fill(color))
            canvas.restore()
        }
        hand(hours / 12, 0.2f, 0.04f, Color.BLACK)
        hand(minutes / 60, 0.31f, 0.03f, Color.BLACK)
        hand(seconds / 60, 0.34f, 0.012f, SECONDS)
        canvas.drawCircle(cx, cy, side * 0.0225f, fill(SECONDS))
    }

    /**
     * The counter as a thermometer whose zero sits halfway up the tube.
     * Each count above the starting value raises the column one step over
     * the middle, and each count below it lowers the column one step under
     * the middle. Twelve counts away the column reaches the end of the tube
     * and stays there. The distance from the start is written next to it
     * as signed degrees.
     */
    private fun drawThermometer(canvas: Canvas, cx: Float, cy: Float, side: Float) {
        val offset = counter.offset
        val steps = min(abs(offset), THERMOMETER_RANGE)
        val tubeX = cx - side * 0.25f
        val tubeWidth = side * 0.15f
        val tubeTop = cy - side * 0.36f
        val tubeBottom = cy + side * 0.12f
        val middle = (tubeTop + tubeBottom) / 2
        val bulbY = cy + side * 0.27f
        val bulb = side * 0.27f
        val direction = if (offset > 0) 1 else -1
        val level = middle - direction * steps.toFloat() / THERMOMETER_RANGE * (tubeBottom - tubeTop) / 2
        // The glass.
        box.set(tubeX - tubeWidth / 2, tubeTop - tubeWidth / 2, tubeX + tubeWidth / 2, bulbY)
        canvas.drawRoundRect(box, tubeWidth / 2, tubeWidth / 2, fill(GLASS))
        canvas.drawCircle(tubeX, bulbY, bulb / 2, fill(Color.WHITE))
        // The column, from the bulb up to the level.
        canvas.drawCircle(tubeX, bulbY, bulb * 0.37f, fill(INK))
        box.set(tubeX - tubeWidth * 0.25f, level - tubeWidth * 0.25f, tubeX + tubeWidth * 0.25f, bulbY)
        canvas.drawRoundRect(box, tubeWidth * 0.25f, tubeWidth * 0.25f, fill(INK))
        // The scale: a long mark at zero and short ones every three counts.
        for (mark in -4..4) {
            val zero = mark == 0
            val wide = side * (if (zero) 0.1f else 0.05f)
            val high = side * (if (zero) 0.022f else 0.012f)
            val x = tubeX + tubeWidth / 2 + side * (if (zero) 0.065f else 0.04f)
            val y = middle - mark / 4f * (tubeBottom - tubeTop) / 2
            box.set(x - wide / 2, y - high / 2, x + wide / 2, y + high / 2)
            canvas.drawRect(box, fill(if (zero) INK else INK_SOFT))
        }
        val sign = if (offset > 0) "+" else if (offset < 0) "−" else ""
        drawCentred(canvas, "$sign${abs(offset)}°", cx + side * 0.2f, cy,
            text(INK, side * 0.46f, condensed), side * 0.52f)
    }

    /**
     * A face that tells at a glance how the counter is doing, on a scale
     * that runs from cold to hot like the thermometer next to it. It follows
     * the factor of the counter, not the counter itself. The icon is green
     * behind the face above zero, red below it and white at zero, and a row
     * of stars counts the points gone into the current mood.
     */
    private fun drawMood(canvas: Canvas, cx: Float, cy: Float, side: Float) {
        val factor = counter.factor
        val stage = MOODS.indexOfLast { factor >= it.first }
        when {
            factor > 0 -> drawTile(canvas, cx, cy, side, 0xFF5CCC66.toInt(), 0xFF21993D.toInt())
            factor < 0 -> drawTile(canvas, cx, cy, side, 0xFFF26157.toInt(), 0xFFCC2929.toInt())
            else -> drawTile(canvas, cx, cy, side, Color.WHITE, 0xFFE0E6F0.toInt())
        }
        drawCentred(canvas, MOODS[stage].second, cx, cy - side * 0.08f, text(Color.BLACK, side * 0.56f, regular))
        // None on the count that enters the mood, one more for each count
        // after that, away from zero. Below zero a mood is entered from its
        // upper end.
        val entry = if (factor > 0) max(MOODS[stage].first, 0)
        else if (stage + 1 < MOODS.size) min(MOODS[stage + 1].first - 1, 0) else 0
        val stars = min(abs(factor - entry), 10)
        if (stars > 0) {
            drawCentred(canvas, "★".repeat(stars), cx, cy + side * 0.36f,
                text(STAR, side * 0.17f, regular), side * 0.84f)
        }
    }

    /**
     * A clock for two alarms: each one is a tinted span of the ring with its
     * hours written large in white. The other hours are small and plain,
     * and a single bell sits in the middle.
     */
    private fun drawAlarms(canvas: Canvas, cx: Float, cy: Float, side: Float) {
        val radius = side * 0.365f
        fun ring(color: Int, cap: Paint.Cap): Paint {
            fill(color)
            paint.style = Paint.Style.STROKE
            paint.strokeWidth = side * 0.21f
            paint.strokeCap = cap
            return paint
        }
        box.set(cx - radius, cy - radius, cx + radius, cy + radius)
        canvas.drawOval(box, ring(0x14000000, Paint.Cap.BUTT))
        // Three o'clock is angle zero; each hour is 30 degrees clockwise.
        for ((from, to, color) in ALARMS) {
            canvas.drawArc(box, from * 30f - 90, ((to - from + 12) % 12) * 30f, false, ring(color, Paint.Cap.ROUND))
        }
        for (hour in 1..12) {
            val onSpan = ALARMS.any { (from, to, _) -> (hour - from + 12) % 12 <= (to - from + 12) % 12 }
            val angle = Math.toRadians(hour * 30.0 - 90)
            val p = if (onSpan) text(Color.WHITE, side * 0.18f, condensed) else text(INK, side * 0.1f, regular)
            drawCentred(canvas, hour.toString(), cx + radius * cos(angle).toFloat(), cy + radius * sin(angle).toFloat(), p)
        }
        drawCentred(canvas, "🔔", cx, cy, text(INK, side * 0.18f, regular))
    }

    // MARK: Touch

    private var downX = 0f
    private var downY = 0f
    private var downAt = 0L

    @SuppressLint("ClickableViewAccessibility")
    override fun onTouchEvent(event: MotionEvent): Boolean {
        when (event.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
                downX = event.x
                downY = event.y
                downAt = event.eventTime
            }
            MotionEvent.ACTION_UP -> {
                val dx = event.x - downX
                val dy = event.y - downY
                val held = event.eventTime - downAt
                when {
                    // A tap anywhere closes the alarms; swipes do not count meanwhile.
                    showingAlarms -> showingAlarms = false
                    hypot(dx, dy) < SWIPE_DISTANCE * resources.displayMetrics.density -> tap(downX, downY, held >= LONG_PRESS)
                    // A sideways swipe leaves the count alone and only spends budget.
                    else -> {
                        counter.step(if (abs(dy) > abs(dx)) (if (dy < 0) 1 else -1) else 0)
                        performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
                    }
                }
                invalidate()
            }
        }
        return true
    }

    private fun tap(x: Float, y: Float, long: Boolean) {
        fun on(cx: Float, cy: Float) = abs(x - cx) < side * 0.625f && abs(y - cy) < side * 0.625f
        when {
            on(rowX(0), rowY) -> showingAlarms = true
            on(rowX(1), rowY) -> {
                counter.reset()
                // The confirmation buzz only exists from Android 11 on.
                val confirm = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) HapticFeedbackConstants.CONFIRM
                else HapticFeedbackConstants.LONG_PRESS
                performHapticFeedback(confirm)
            }
            on(dockX(0), dockY) -> onOpenPhone()
            // The badge of the second dock icon is repainted only here.
            on(dockX(1), dockY) -> {
                counter.repaintSwipesLeft()
                performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP)
            }
            // The third dock icon, whose badge is the divisor, changes it.
            on(dockX(2), dockY) -> onEditDivisor()
            // The last one picks another background picture, and a long
            // press on it goes back to the bundled one.
            on(dockX(DOCK_X.lastIndex), dockY) -> if (long) {
                pickedBackground.delete()
                reloadBackground()
            } else onPickBackground()
        }
    }

    private companion object {
        // Geometry of the picture, as fractions of its width (x, sizes) and
        // of its height (y).
        val ROW_X = floatArrayOf(0.1454f, 0.3815f, 0.6176f)
        const val ROW_Y = 0.6858f
        const val ROW_LABEL_Y = 0.7392f
        val DOCK_X = floatArrayOf(0.1454f, 0.3815f, 0.6176f, 0.8537f)
        const val DOCK_Y = 0.8342f
        const val ICON_SIDE = 0.148f
        const val CORNER = 0.235f
        /** The icons of the picture are round. */
        const val DOCK_CORNER = 0.5f

        const val SWIPE_DISTANCE = 30f   // dp
        const val LONG_PRESS = 1000L     // ms
        const val THERMOMETER_RANGE = 12

        val LCD = Color.rgb(189, 194, 179)
        val INK = Color.rgb(26, 31, 26)
        val INK_SOFT = Color.argb(140, 26, 31, 26)
        val GLASS = Color.argb(230, 255, 255, 255)
        val BADGE = Color.rgb(235, 77, 66)
        val SECONDS = Color.rgb(242, 64, 51)
        val STAR = Color.rgb(242, 158, 0)

        /** The two alarms: from an hour, clockwise to an hour, in a colour. */
        val ALARMS = listOf(
            Triple(2, 6, Color.argb(230, 13, 128, 38)),
            Triple(10, 1, Color.argb(230, 217, 38, 38)),
        )

        /** Where each mood starts, from the worst to the best, with its face. */
        val MOODS = listOf(
            Int.MIN_VALUE to "🥶",   // cold face, blue
            -3 to "😨",              // fearful
            -2 to "🤧",              // sneezing
            -1 to "😷",              // medical mask
            0 to "🙂",               // slightly smiling
            2 to "☺️",               // smiling, blushing
            3 to "🥵",               // hot face
            5 to "🤬",               // red, with symbols on the mouth
        )
    }
}
