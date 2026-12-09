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
 * own in its empty bottom row, one of which shows the counter, a badge on a
 * dock icon and a few dock icons as controls. Swipes drive the counter.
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
    private var showingWeather = false
    /** Whether each alarm of the list is on, for as long as the list is open. */
    private val alarmOn = BooleanArray(ALARMS.size)
    /** Where the switch of each alarm was last drawn. */
    private val alarmSwitch = Array(ALARMS.size) { RectF() }

    private val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
    private val box = RectF()
    private val regular = Typeface.create("sans-serif", Typeface.NORMAL)
    private val light = Typeface.create("sans-serif-light", Typeface.NORMAL)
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
            drawAlarms(canvas)
            return
        }
        if (showingWeather) {
            drawWeatherScreen(canvas)
            return
        }
        background?.let {
            box.set(left, top, left + scale, top + pictureHeight)
            paint.reset()
            paint.flags = Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG
            canvas.drawBitmap(it, null, box, paint)
        }
        drawClockIcon(canvas, rowX(0), rowY, side)
        val labelY = top + pictureHeight * ROW_LABEL_Y
        drawLabel(canvas, "Alarm", rowX(0), labelY)
        drawWeather(canvas, rowX(1), rowY, side)
        drawLabel(canvas, "Clima", rowX(1), labelY)
        // Phone leaves for the dialer and the last icon picks another
        // background picture: both are marked by a soft shadow.
        drawDockMark(canvas, dockX(0))
        drawDockMark(canvas, dockX(DOCK_X.lastIndex))
        // The second dock icon resets everything: a badge that always reads zero tells it apart.
        drawBadge(canvas, "0", dockX(1), dockY)
        drawBadge(canvas, counter.divisor.toString(), dockX(2), dockY)
        // The clock icon shows the time of day: keep its hands moving.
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

    /**
     * A weather icon that tells the factor of the counter without a number.
     * At zero it is a plain yellow sun. Above zero the sun grows five rays
     * for each point and turns from yellow to orange to red. Below zero it
     * is a moon at night, with one large crater for each point.
     */
    private fun drawWeather(canvas: Canvas, cx: Float, cy: Float, side: Float, tile: Boolean = true) {
        val factor = counter.factor
        drawWeatherPicture(canvas, cx, cy, side, tile)
        // On the icon the factor is also written small, as a temperature.
        if (tile) {
            val p = text(Color.WHITE, side * 0.2f, medium)
            p.textAlign = Paint.Align.LEFT
            canvas.drawText("$factor\u00b0", cx - side * 0.41f, cy - side * 0.25f, p)
        }
    }

    private fun drawWeatherPicture(canvas: Canvas, cx: Float, cy: Float, side: Float, tile: Boolean) {
        val factor = counter.factor
        if (factor < 0) {
            if (tile) drawTile(canvas, cx, cy, side, 0xFF0A1230.toInt(), 0xFF243468.toInt())
            val r = side * 0.33f
            for ((x, y) in NIGHT_STARS) {
                canvas.drawCircle(cx + side * (x - 0.5f), cy + side * (y - 0.5f), side * 0.017f, fill(0xFFE6EBFF.toInt()))
            }
            canvas.drawCircle(cx, cy, r, fill(0xFFE2E4EA.toInt()))
            for (i in 0 until min(-factor, CRATERS.size)) {
                val x = cx + CRATERS[i][0] * r
                val y = cy + CRATERS[i][1] * r
                val q = CRATERS[i][2] * r
                canvas.drawCircle(x, y, q, fill(0xFFA0A4B0.toInt()))
                canvas.drawCircle(x + q * 0.07f, y + q * 0.15f, q * 0.78f, fill(0xFFBABEC8.toInt()))
            }
            return
        }
        if (tile) drawTile(canvas, cx, cy, side, 0xFF3A94F0.toInt(), 0xFF78C4FA.toInt())
        // Yellow at zero, orange halfway and red from five points on.
        val t = min(factor, 5) / 5f
        val colour = if (t <= 0.5f) Color.rgb(255, (204 - 64 * t * 2).toInt(), 0)
        else Color.rgb((255 - 23 * (t * 2 - 1)).toInt(), (140 - 100 * (t * 2 - 1)).toInt(), (30 * (t * 2 - 1)).toInt())
        val r = side * 0.2f
        val rays = min(factor, MAX_RAY_POINTS) * 5
        val few = rays <= 12
        fill(colour)
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = side * (if (few) 0.035f else 0.022f)
        for (i in 0 until rays) {
            val a = 2 * Math.PI * i / rays - Math.PI / 2
            val from = r * 1.25f
            val to = r * (if (few) 1.95f else 1.8f)
            val dx = Math.cos(a).toFloat()
            val dy = Math.sin(a).toFloat()
            canvas.drawLine(cx + from * dx, cy + from * dy, cx + to * dx, cy + to * dy, paint)
        }
        canvas.drawCircle(cx, cy, r, fill(colour))
    }

    /**
     * A skin of a weather app that tells the counter as a temperature in
     * degrees Celsius: warm above the start, cold below it. The factor is
     * the "feels like" temperature and the divisor is the UV index.
     */
    private fun drawWeatherScreen(canvas: Canvas) {
        val dp = resources.displayMetrics.density
        @Suppress("DEPRECATION")
        val barTop = rootWindowInsets?.systemWindowInsetTop?.toFloat() ?: 0f
        val wide = width.toFloat()
        val cold = counter.offset < 0
        fun label(alpha: Int, sp: Float, face: Typeface = regular): Paint {
            val p = text(Color.argb(alpha, 255, 255, 255), sp * dp, face)
            p.textAlign = Paint.Align.LEFT
            return p
        }
        fill(Color.BLACK)
        paint.shader = LinearGradient(
            0f, 0f, 0f, height.toFloat(),
            if (cold) 0xFF0A1230.toInt() else 0xFF2A78D6.toInt(), if (cold) 0xFF2B3D75.toInt() else 0xFF78BAF2.toInt(),
            Shader.TileMode.CLAMP,
        )
        canvas.drawRect(0f, 0f, wide, height.toFloat(), paint)
        canvas.drawText("Mi ubicaci\u00f3n", 24 * dp, barTop + 44 * dp, label(255, 22f))
        canvas.drawText("Ahora", 24 * dp, barTop + 104 * dp, label(190, 16f))
        val degrees = label(255, 92f, light)
        val reading = "${counter.offset}\u00b0"
        canvas.drawText(reading, 24 * dp, barTop + 196 * dp, degrees)
        val after = 24 * dp + degrees.measureText(reading)
        canvas.drawText("C", after + 2 * dp, barTop + 152 * dp, label(255, 30f))
        drawWeather(canvas, wide - 92 * dp, barTop + 160 * dp, 150 * dp, tile = false)
        val condition = if (counter.offset > 0) "Soleado" else if (cold) "Fr\u00edo" else "Despejado"
        canvas.drawText(condition, 24 * dp, barTop + 236 * dp, label(255, 20f, medium))
        canvas.drawText("Sensaci\u00f3n t\u00e9rmica: ${counter.factor}\u00b0", 24 * dp, barTop + 264 * dp, label(200, 16f))
        val cardTop = barTop + 300 * dp
        val gap = 12 * dp
        val cardWide = (wide - 32 * dp - gap) / 2
        val cards = listOf("Sensaci\u00f3n t\u00e9rmica" to "${counter.factor}\u00b0", "\u00cdndice UV" to counter.divisor.toString())
        for ((index, card) in cards.withIndex()) {
            val x = 16 * dp + index * (cardWide + gap)
            box.set(x, cardTop, x + cardWide, cardTop + 112 * dp)
            canvas.drawRoundRect(box, 24 * dp, 24 * dp, fill(Color.argb(40, 255, 255, 255)))
            canvas.drawText(card.first, x + 16 * dp, cardTop + 32 * dp, label(200, 14f))
            canvas.drawText(card.second, x + 16 * dp, cardTop + 84 * dp, label(255, 36f))
        }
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
     * that shows the time of day. Its thin red seconds hand does not run:
     * it shows the counter, two seconds for each unit, so it rests on 12 at
     * zero, sits on the 2 at +5 and on the 10 at -5, and is back on 12
     * after thirty units. The hand is green above zero, red below it and
     * orange at zero.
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
        val minutes = now.get(Calendar.MINUTE) + now.get(Calendar.SECOND) / 60f
        val seconds = Math.floorMod(counter.offset, 30) * 2f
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
        val handColor = when {
            counter.offset > 0 -> HAND_ABOVE
            counter.offset < 0 -> HAND_BELOW
            else -> HAND_ZERO
        }
        hand(seconds / 60, 0.34f, 0.02f, handColor)
        canvas.drawCircle(cx, cy, side * 0.0275f, fill(handColor))
    }

    /**
     * The list of alarms of the Clock app, as it looks with two alarms set:
     * one in the morning, turned on, and one in the afternoon, turned off.
     * Only the switches work, and what they are left at is forgotten as
     * soon as the list closes.
     */
    private fun drawAlarms(canvas: Canvas) {
        val dp = resources.displayMetrics.density
        @Suppress("DEPRECATION")
        val barTop = rootWindowInsets?.systemWindowInsetTop?.toFloat() ?: 0f
        @Suppress("DEPRECATION")
        val barBottom = rootWindowInsets?.systemWindowInsetBottom?.toFloat() ?: 0f
        val wide = width.toFloat()
        fun label(color: Int, sp: Float, face: Typeface = regular): Paint {
            val p = text(color, sp * dp, face)
            p.textAlign = Paint.Align.LEFT
            return p
        }
        fun stroke(color: Int, widthDp: Float = 2f): Paint {
            fill(color)
            paint.style = Paint.Style.STROKE
            paint.strokeWidth = widthDp * dp
            paint.strokeCap = Paint.Cap.ROUND
            paint.strokeJoin = Paint.Join.ROUND
            return paint
        }
        canvas.drawColor(CLOCK_BG)
        canvas.drawText("Alarma", 24 * dp, barTop + 44 * dp, label(CLOCK_TEXT, 22f))
        for (dot in -1..1) canvas.drawCircle(wide - 28 * dp, barTop + 36 * dp + dot * 7 * dp, 2 * dp, fill(CLOCK_TEXT))

        var cardTop = barTop + 76 * dp
        for ((index, alarm) in ALARMS.withIndex()) {
            val on = alarmOn[index]
            val ink = if (on) CLOCK_TEXT else CLOCK_MUTED
            box.set(16 * dp, cardTop, wide - 16 * dp, cardTop + 150 * dp)
            canvas.drawRoundRect(box, 28 * dp, 28 * dp, fill(CLOCK_CARD))
            canvas.drawText(ALARM_NAMES[index], 40 * dp, cardTop + 38 * dp, label(ink, 14f, medium))
            // Every label shares one paint, so the time is set up last.
            val time = label(ink, 52f)
            val afterTime = 40 * dp + time.measureText(alarm.first)
            canvas.drawText(alarm.first, 40 * dp, cardTop + 92 * dp, time)
            canvas.drawText(alarm.second, afterTime + 6 * dp, cardTop + 92 * dp, label(ink, 22f))
            canvas.drawText(if (on) "Todos los días" else "No programada", 40 * dp, cardTop + 124 * dp, label(ink, 14f))
            // The arrow that would unfold the card.
            val arrowX = wide - 50 * dp
            val arrowY = cardTop + 34 * dp
            canvas.drawCircle(arrowX, arrowY, 14 * dp, fill(CLOCK_CHIP))
            canvas.drawLine(arrowX - 5 * dp, arrowY - 2 * dp, arrowX, arrowY + 3 * dp, stroke(CLOCK_TEXT))
            canvas.drawLine(arrowX, arrowY + 3 * dp, arrowX + 5 * dp, arrowY - 2 * dp, stroke(CLOCK_TEXT))
            // The switch.
            val track = alarmSwitch[index]
            track.set(wide - 92 * dp, cardTop + 96 * dp, wide - 40 * dp, cardTop + 128 * dp)
            if (on) {
                canvas.drawRoundRect(track, 16 * dp, 16 * dp, fill(CLOCK_PRIMARY))
                canvas.drawCircle(track.right - 16 * dp, track.centerY(), 12 * dp, fill(CLOCK_ON_PRIMARY))
            } else {
                canvas.drawRoundRect(track, 16 * dp, 16 * dp, fill(CLOCK_CHIP))
                box.set(track.left + dp, track.top + dp, track.right - dp, track.bottom - dp)
                canvas.drawRoundRect(box, 15 * dp, 15 * dp, stroke(CLOCK_MUTED))
                canvas.drawCircle(track.left + 16 * dp, track.centerY(), 8 * dp, fill(CLOCK_MUTED))
            }
            cardTop += 158 * dp
        }

        // The bar at the bottom, with the tab of the alarms selected.
        val navTop = height - barBottom - 80 * dp
        box.set(0f, navTop, wide, height.toFloat())
        canvas.drawRect(box, fill(CLOCK_NAV))
        val tabs = listOf("Alarma", "Reloj", "Temporizador", "Cronómetro", "Hora de dormir")
        val tabWide = wide / tabs.size
        for ((index, name) in tabs.withIndex()) {
            val x = tabWide * (index + 0.5f)
            val y = navTop + 28 * dp
            val selected = index == 0
            if (selected) {
                box.set(x - 32 * dp, y - 16 * dp, x + 32 * dp, y + 16 * dp)
                canvas.drawRoundRect(box, 16 * dp, 16 * dp, fill(CLOCK_CONTAINER))
            }
            val ink = if (selected) CLOCK_ON_CONTAINER else CLOCK_SOFT
            val r = 8 * dp
            when (index) {
                0 -> {  // an alarm clock: a dial with two bells
                    canvas.drawCircle(x, y + dp, r, stroke(ink))
                    canvas.drawLine(x, y + dp, x, y - 4 * dp, stroke(ink))
                    canvas.drawLine(x, y + dp, x + 3 * dp, y + 3 * dp, stroke(ink))
                    canvas.drawLine(x - 10 * dp, y - 6 * dp, x - 6 * dp, y - 10 * dp, stroke(ink))
                    canvas.drawLine(x + 10 * dp, y - 6 * dp, x + 6 * dp, y - 10 * dp, stroke(ink))
                }
                1 -> {  // a clock
                    canvas.drawCircle(x, y, r + dp, stroke(ink))
                    canvas.drawLine(x, y, x, y - 5 * dp, stroke(ink))
                    canvas.drawLine(x, y, x + 4 * dp, y + 2 * dp, stroke(ink))
                }
                2 -> {  // an hourglass
                    canvas.drawLine(x - 6 * dp, y - 9 * dp, x + 6 * dp, y - 9 * dp, stroke(ink))
                    canvas.drawLine(x - 6 * dp, y + 9 * dp, x + 6 * dp, y + 9 * dp, stroke(ink))
                    canvas.drawLine(x - 6 * dp, y - 9 * dp, x + 6 * dp, y + 9 * dp, stroke(ink))
                    canvas.drawLine(x + 6 * dp, y - 9 * dp, x - 6 * dp, y + 9 * dp, stroke(ink))
                }
                3 -> {  // a stopwatch
                    canvas.drawCircle(x, y + 2 * dp, r, stroke(ink))
                    canvas.drawLine(x - 3 * dp, y - 10 * dp, x + 3 * dp, y - 10 * dp, stroke(ink))
                    canvas.drawLine(x, y + 2 * dp, x, y - 3 * dp, stroke(ink))
                }
                else -> {  // a bed
                    canvas.drawLine(x - 10 * dp, y - 7 * dp, x - 10 * dp, y + 8 * dp, stroke(ink))
                    canvas.drawLine(x - 10 * dp, y + 4 * dp, x + 10 * dp, y + 4 * dp, stroke(ink))
                    canvas.drawLine(x + 10 * dp, y - dp, x + 10 * dp, y + 8 * dp, stroke(ink))
                    canvas.drawLine(x - 4 * dp, y - dp, x + 10 * dp, y - dp, stroke(ink))
                    canvas.drawCircle(x - 6 * dp, y - dp, 2 * dp, fill(ink))
                }
            }
            drawCentred(canvas, name, x, navTop + 56 * dp,
                text(if (selected) CLOCK_TEXT else CLOCK_SOFT, 12 * dp, if (selected) medium else regular), tabWide - 4 * dp)
        }

        // The round button that would add an alarm.
        val addY = navTop - 64 * dp
        canvas.drawCircle(wide / 2, addY, 40 * dp, fill(CLOCK_CONTAINER))
        canvas.drawLine(wide / 2 - 11 * dp, addY, wide / 2 + 11 * dp, addY, stroke(CLOCK_ON_CONTAINER, 2.5f))
        canvas.drawLine(wide / 2, addY - 11 * dp, wide / 2, addY + 11 * dp, stroke(CLOCK_ON_CONTAINER, 2.5f))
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
                    // On the alarms a tap on a switch flips it and a tap
                    // anywhere else closes them; swipes do not count meanwhile.
                    // The weather closes on a tap. Swipes keep counting over
                    // it, so its numbers can be watched as they change.
                    showingWeather && hypot(dx, dy) < SWIPE_DISTANCE * resources.displayMetrics.density -> showingWeather = false
                    showingAlarms -> {
                        val flipped = alarmSwitch.indexOfFirst { abs(downX - it.centerX()) < it.width() && abs(downY - it.centerY()) < it.height() }
                        if (flipped >= 0) {
                            alarmOn[flipped] = !alarmOn[flipped]
                            performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP)
                        } else showingAlarms = false
                    }
                    hypot(dx, dy) < SWIPE_DISTANCE * resources.displayMetrics.density -> tap(downX, downY, held >= LONG_PRESS)
                    // A swipe down adds and a swipe up subtracts. A sideways
                    // swipe leaves the count alone and only spends budget.
                    else -> {
                        val delta = if (abs(dy) > abs(dx)) (if (dy > 0) 1 else -1) else 0
                        counter.step(delta)
                        // One tap says the tally moved. Three say it did not:
                        // the swipe went sideways and only spent budget.
                        performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY)
                        if (delta == 0) for (tap in 1..2) {
                            postDelayed({ performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY) }, tap * SIDE_TAP_GAP)
                        }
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
            on(rowX(0), rowY) -> {
                // The alarms always open as they were set, not as they were left.
                ALARMS.forEachIndexed { index, alarm -> alarmOn[index] = alarm.third }
                showingAlarms = true
            }
            on(rowX(1), rowY) -> showingWeather = true
            on(dockX(1), dockY) -> {
                counter.reset()
                // The confirmation buzz only exists from Android 11 on.
                val confirm = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) HapticFeedbackConstants.CONFIRM
                else HapticFeedbackConstants.LONG_PRESS
                performHapticFeedback(confirm)
            }
            on(dockX(0), dockY) -> onOpenPhone()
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
        const val MAX_RAY_POINTS = 6
        /** Centre and radius of each crater, as fractions of the radius of the moon. */
        val CRATERS = arrayOf(
            floatArrayOf(-0.30f, -0.28f, 0.24f), floatArrayOf(0.34f, -0.12f, 0.20f), floatArrayOf(-0.08f, 0.36f, 0.22f),
            floatArrayOf(0.36f, 0.40f, 0.16f), floatArrayOf(-0.46f, 0.20f, 0.15f), floatArrayOf(0.06f, -0.50f, 0.14f),
            floatArrayOf(0.02f, -0.02f, 0.13f),
        )
        val NIGHT_STARS = listOf(0.14f to 0.16f, 0.86f to 0.2f, 0.8f to 0.84f, 0.16f to 0.8f, 0.5f to 0.08f)
        val ROW_X = floatArrayOf(0.1454f, 0.3815f, 0.6176f)
        const val ROW_Y = 0.6858f
        const val ROW_LABEL_Y = 0.7392f
        val DOCK_X = floatArrayOf(0.1454f, 0.3815f, 0.6176f, 0.8537f)
        const val DOCK_Y = 0.8342f
        const val ICON_SIDE = 0.148f
        const val CORNER = 0.235f
        /** The icons of the picture are round. */
        const val DOCK_CORNER = 0.5f

        const val SWIPE_DISTANCE = 16f   // dp
        const val SIDE_TAP_GAP = 90L     // ms
        const val LONG_PRESS = 1000L     // ms

        val BADGE = Color.rgb(235, 77, 66)
        val HAND_ABOVE = Color.rgb(26, 168, 56)
        val HAND_BELOW = Color.rgb(230, 31, 31)
        val HAND_ZERO = Color.rgb(255, 148, 0)
        val STAR = Color.rgb(242, 158, 0)

        /** The alarms of the list: the time, its half of the day, and whether it is on. */
        /** The name each alarm was given. */
        val ALARM_NAMES = listOf("Wake-UP", "Lie-DN")
        val ALARMS = listOf(
            Triple("10:01", "a. m.", false),
            Triple("2:06", "p. m.", true),
        )

        // The dark look of the Clock app.
        val CLOCK_BG = Color.rgb(18, 19, 22)
        val CLOCK_CARD = Color.rgb(31, 32, 37)
        val CLOCK_CHIP = Color.rgb(48, 49, 56)
        val CLOCK_NAV = Color.rgb(27, 28, 33)
        val CLOCK_TEXT = Color.rgb(227, 226, 230)
        val CLOCK_SOFT = Color.rgb(196, 198, 208)
        val CLOCK_MUTED = Color.rgb(142, 144, 153)
        val CLOCK_PRIMARY = Color.rgb(168, 199, 250)
        val CLOCK_ON_PRIMARY = Color.rgb(6, 46, 111)
        val CLOCK_CONTAINER = Color.rgb(0, 74, 119)
        val CLOCK_ON_CONTAINER = Color.rgb(194, 231, 255)

    }
}
