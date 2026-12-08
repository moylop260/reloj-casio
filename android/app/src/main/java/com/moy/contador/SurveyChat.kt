package com.moy.contador

import android.app.Dialog
import android.content.Context
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.text.InputFilter
import android.text.InputType
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.view.WindowInsets
import android.view.WindowManager
import android.view.inputmethod.EditorInfo
import android.widget.EditText
import android.widget.ImageButton
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

/**
 * A conversation in the style of a text messages app that asks for a number,
 * as a survey by text message would, and thanks for every valid answer.
 * [onAnswer] gets each valid answer as soon as it is sent.
 */
class SurveyChat(context: Context, private val onAnswer: (Int) -> Unit) :
    Dialog(context, android.R.style.Theme_Material_Light_NoActionBar) {

    private val density = context.resources.displayMetrics.density
    private fun dp(value: Int) = (value * density).toInt()

    private val question = context.getString(R.string.survey_question, ANSWERS.first, ANSWERS.last)
    private val list = LinearLayout(context).apply {
        orientation = LinearLayout.VERTICAL
        setPadding(dp(12), dp(12), dp(12), dp(12))
    }
    private val scroll = ScrollView(context).apply {
        isFillViewport = true
        addView(list, MATCH_PARENT, WRAP_CONTENT)
    }
    private val field = EditText(context).apply {
        inputType = InputType.TYPE_CLASS_NUMBER
        filters = arrayOf(InputFilter.LengthFilter(4))
        imeOptions = EditorInfo.IME_ACTION_SEND
        hint = context.getString(R.string.survey_hint)
        textSize = 16f
        setTextColor(INK)
        setHintTextColor(Color.rgb(0x5F, 0x63, 0x68))
        background = pill(Color.rgb(0xF0, 0xF4, 0xF9), 26)
        setPadding(dp(20), dp(14), dp(20), dp(14))
        // The send key of the keyboard, or Enter on a physical one.
        setOnEditorActionListener { _, _, event ->
            if (event == null || event.action == KeyEvent.ACTION_DOWN) send()
            true
        }
    }

    init {
        val root = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(Color.WHITE)
            addView(header(), MATCH_PARENT, dp(64))
            addView(scroll, LinearLayout.LayoutParams(MATCH_PARENT, 0, 1f))
            addView(inputBar(), MATCH_PARENT, WRAP_CONTENT)
        }
        setContentView(root)
        window?.apply {
            statusBarColor = Color.WHITE
            navigationBarColor = Color.WHITE
            @Suppress("DEPRECATION")
            decorView.systemUiVisibility = View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR or View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR
            setSoftInputMode(
                WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE or WindowManager.LayoutParams.SOFT_INPUT_STATE_VISIBLE
            )
            // From Android 11 on the window is laid out edge to edge, so the
            // bars and the keyboard are kept clear by hand.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                setDecorFitsSystemWindows(false)
                root.setOnApplyWindowInsetsListener { view, insets ->
                    val bars = insets.getInsets(WindowInsets.Type.systemBars() or WindowInsets.Type.ime())
                    view.setPadding(bars.left, bars.top, bars.right, bars.bottom)
                    scrollToEnd()
                    insets
                }
            }
        }
        add(question, mine = false)
        field.requestFocus()
    }

    /** The bar on top: a way back, and the sender next to its picture. */
    private fun header() = LinearLayout(context).apply {
        gravity = Gravity.CENTER_VERTICAL
        setPadding(dp(4), 0, dp(12), 0)
        addView(ImageButton(context).apply {
            setImageResource(R.drawable.ic_back)
            setBackgroundColor(Color.TRANSPARENT)
            contentDescription = context.getString(R.string.survey_back)
            setOnClickListener { dismiss() }
        }, dp(48), dp(48))
        val sender = context.getString(R.string.survey_sender)
        addView(TextView(context).apply {
            text = sender.take(1)
            textSize = 18f
            gravity = Gravity.CENTER
            setTextColor(Color.WHITE)
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.rgb(0x1E, 0x8E, 0x3E))
            }
        }, LinearLayout.LayoutParams(dp(40), dp(40)).apply { marginStart = dp(4) })
        addView(TextView(context).apply {
            text = sender
            textSize = 20f
            setTextColor(INK)
        }, LinearLayout.LayoutParams(WRAP_CONTENT, WRAP_CONTENT).apply { marginStart = dp(14) })
    }

    /** The field at the bottom and its send button. */
    private fun inputBar() = LinearLayout(context).apply {
        gravity = Gravity.CENTER_VERTICAL
        setPadding(dp(10), dp(6), dp(6), dp(8))
        addView(field, LinearLayout.LayoutParams(0, WRAP_CONTENT, 1f))
        addView(ImageButton(context).apply {
            setImageResource(R.drawable.ic_send)
            setBackgroundColor(Color.TRANSPARENT)
            contentDescription = context.getString(R.string.survey_send)
            setOnClickListener { send() }
        }, dp(48), dp(48))
    }

    private fun pill(color: Int, radius: Int) = GradientDrawable().apply {
        setColor(color)
        cornerRadius = radius * density
    }

    /** Adds a bubble: the user's own on the right, the sender's on the left. */
    private fun add(text: String, mine: Boolean) {
        list.addView(TextView(context).apply {
            this.text = text
            textSize = 16f
            setTextColor(if (mine) Color.WHITE else INK)
            background = pill(if (mine) BLUE else Color.rgb(0xE9, 0xEE, 0xF6), 20)
            setPadding(dp(16), dp(10), dp(16), dp(10))
            maxWidth = (context.resources.displayMetrics.widthPixels * 0.75f).toInt()
        }, LinearLayout.LayoutParams(WRAP_CONTENT, WRAP_CONTENT).apply {
            gravity = if (mine) Gravity.END else Gravity.START
            topMargin = dp(4)
        })
        scrollToEnd()
    }

    private fun scrollToEnd() {
        // Not `fullScroll`: that one takes the focus away from the field.
        scroll.post { scroll.smoothScrollTo(0, list.height) }
    }

    /**
     * Sends what is typed. A number of the survey is taken and thanked for;
     * anything else gets the question again.
     */
    private fun send() {
        val text = field.text.toString().trim()
        if (text.isEmpty()) return
        field.text.clear()
        add(text, mine = true)
        val answer = text.toIntOrNull()?.takeIf { it in ANSWERS }
        answer?.let(onAnswer)
        list.postDelayed({
            add(if (answer == null) question else context.getString(R.string.survey_thanks), mine = false)
        }, 700)
    }

    private companion object {
        /** The numbers the survey takes. */
        val ANSWERS = 1..6
        val INK = Color.rgb(0x1F, 0x1F, 0x1F)
        val BLUE = Color.rgb(0x0B, 0x57, 0xD0)
    }
}
