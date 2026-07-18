package com.example.mynudge.my_nudge

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.widget.Button
import android.widget.Spinner

class WidgetConfigureActivity : Activity() {

    private var appWidgetId = AppWidgetManager.INVALID_APPWIDGET_ID

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setResult(RESULT_CANCELED)
        setContentView(R.layout.widget_configure)

        val intent = intent
        val extras = intent.extras
        if (extras != null) {
            appWidgetId = extras.getInt(
                AppWidgetManager.EXTRA_APPWIDGET_ID,
                AppWidgetManager.INVALID_APPWIDGET_ID
            )
        }

        if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }

        val spinnerTransparency = findViewById<Spinner>(R.id.spinner_transparency)
        val spinnerTheme = findViewById<Spinner>(R.id.spinner_theme)
        val btnSave = findViewById<Button>(R.id.button_save)

        btnSave.setOnClickListener {
            val transparency = spinnerTransparency.selectedItemPosition
            val theme = spinnerTheme.selectedItemPosition

            saveWidgetPref(this, appWidgetId, "transparency", transparency)
            saveWidgetPref(this, appWidgetId, "theme", theme)

            val appWidgetManager = AppWidgetManager.getInstance(this)
            MyNudgeWidgetProvider.updateAppWidget(this, appWidgetManager, appWidgetId)

            val resultValue = Intent()
            resultValue.putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
            setResult(RESULT_OK, resultValue)
            finish()
        }
    }

    companion object {
        private const val PREFS_NAME = "com.example.mynudge.my_nudge.MyNudgeWidgetProvider"
        
        internal fun saveWidgetPref(context: Context, appWidgetId: Int, key: String, value: Int) {
            val prefs = context.getSharedPreferences(PREFS_NAME, 0).edit()
            prefs.putInt("${key}_$appWidgetId", value)
            prefs.apply()
        }

        internal fun loadWidgetPref(context: Context, appWidgetId: Int, key: String, defaultValue: Int): Int {
            val prefs = context.getSharedPreferences(PREFS_NAME, 0)
            return prefs.getInt("${key}_$appWidgetId", defaultValue)
        }
    }
}
