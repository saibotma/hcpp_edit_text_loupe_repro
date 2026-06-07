package com.example.hcpp_edit_text_loupe_repro

import android.content.Context
import android.graphics.Color
import android.text.InputType
import android.view.Gravity
import android.view.View
import android.widget.EditText
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory("native-edit-text", NativeEditTextFactory())
    }
}

private class NativeEditTextFactory : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        val mode = (args as? Map<*, *>)?.get("mode") as? String ?: "transparent"
        return NativeEditTextPlatformView(context, mode)
    }
}

private class NativeEditTextPlatformView(
    context: Context,
    mode: String,
) : PlatformView {
    private val editText = EditText(context).apply {
        setText(
            "Drag the cursor or select this native Android EditText text. " +
                "The Flutter background behind this view should be visible " +
                "inside the magnifier when the native background is transparent."
        )
        setTextColor(Color.BLACK)
        setTextSize(20f)
        inputType = InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_MULTI_LINE
        setSingleLine(false)
        minLines = 4
        maxLines = 6
        gravity = Gravity.TOP or Gravity.START
        if (mode == "transparent") {
            setPadding(24, 24, 24, 24)
            setBackgroundColor(Color.TRANSPARENT)
        } else {
            setPadding(4, 4, 4, 4)
            setBackgroundColor(Color.WHITE)
        }
    }

    override fun getView(): View = editText

    override fun dispose() = Unit
}
