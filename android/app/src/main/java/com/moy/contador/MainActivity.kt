package com.moy.contador

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.View
import android.view.WindowManager
import java.io.File

class MainActivity : Activity() {
    private lateinit var home: HomeView

    /** A picture the user picked to replace the bundled background. */
    private val pickedBackground get() = File(filesDir, "picked-background.jpg")

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        drawBehindSystemBars()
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

    /** Lets the picture reach under the status and the navigation bars. */
    private fun drawBehindSystemBars() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.setDecorFitsSystemWindows(false)
        } else {
            @Suppress("DEPRECATION")
            window.decorView.systemUiVisibility = View.SYSTEM_UI_FLAG_LAYOUT_STABLE or
                View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN or
                View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
        }
    }

    /** Opens the survey by text message whose answer becomes the divisor. */
    private fun editDivisor() {
        SurveyChat(this, home::setDivisor).show()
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
