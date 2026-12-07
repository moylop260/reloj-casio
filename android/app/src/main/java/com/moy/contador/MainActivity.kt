package com.moy.contador

import android.app.Activity
import android.app.AlertDialog
import android.content.Intent
import android.os.Bundle
import android.text.InputType
import android.view.WindowManager
import android.widget.EditText
import android.widget.FrameLayout
import java.io.File

class MainActivity : Activity() {
    private lateinit var home: HomeView

    /** A picture the user picked to replace the bundled background. */
    private val pickedBackground get() = File(filesDir, "picked-background.jpg")

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.setDecorFitsSystemWindows(false)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        home = HomeView(this, Counter(getPreferences(MODE_PRIVATE)), pickedBackground)
        home.onOpenPhone = { startActivity(Intent(Intent.ACTION_DIAL)) }
        home.onPickBackground = {
            val pick = Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("image/*")
            @Suppress("DEPRECATION")
            startActivityForResult(pick, PICK_BACKGROUND)
        }
        home.onEditDivisor = { editDivisor() }
        setContentView(home)
    }

    /** Asks for a whole number to use as the divisor: a bare field, no words. */
    private fun editDivisor() {
        val field = EditText(this).apply {
            inputType = InputType.TYPE_CLASS_NUMBER
            hint = Counter.INITIAL_DIVISOR.toString()
        }
        val margin = (20 * resources.displayMetrics.density).toInt()
        val box = FrameLayout(this).apply {
            setPadding(margin, margin / 2, margin, 0)
            addView(field)
        }
        AlertDialog.Builder(this, R.style.Prompt)
            .setView(box)
            .setPositiveButton(android.R.string.ok) { _, _ ->
                field.text.toString().trim().toIntOrNull()?.let(home::setDivisor)
            }
            .setNegativeButton(android.R.string.cancel, null)
            .show()
    }

    @Deprecated("Deprecated in the platform; kept to stay free of support libraries")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        val picture = data?.data
        if (requestCode != PICK_BACKGROUND || resultCode != RESULT_OK || picture == null) return
        contentResolver.openInputStream(picture)?.use { source ->
            pickedBackground.outputStream().use { source.copyTo(it) }
        }
        home.reloadBackground()
    }

    private companion object {
        const val PICK_BACKGROUND = 1
    }
}
