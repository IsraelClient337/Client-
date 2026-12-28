package com.lunaris.chess

import android.app.*
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.PixelFormat
import android.hardware.display.DisplayManager
import android.hardware.display.VirtualDisplay
import android.media.Image
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.IBinder
import android.view.Gravity
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.atomic.AtomicBoolean

class CaptureOverlayService : Service() {
    private var projection: MediaProjection? = null
    private var display: VirtualDisplay? = null
    private var reader: ImageReader? = null
    private var panel: LinearLayout? = null
    private var status: TextView? = null
    private var windowManager: WindowManager? = null
    private val frameBusy = AtomicBoolean(false)
    private var lastFrameFile: File? = null
    private var lastSavedAt = 0L

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val code = intent?.getIntExtra("resultCode", Activity.RESULT_CANCELED) ?: Activity.RESULT_CANCELED
        @Suppress("DEPRECATION")
        val data = intent?.getParcelableExtra<Intent>("resultData")
        if (code != Activity.RESULT_OK || data == null) { stopSelf(); return START_NOT_STICKY }
        createNotification()
        val manager = getSystemService(Context.MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
        projection = manager.getMediaProjection(code, data)
        projection?.registerCallback(object : MediaProjection.Callback() {
            override fun onStop() { stopSelf() }
        }, null)
        startCapture()
        showOverlay()
        return START_NOT_STICKY
    }

    private fun createNotification() {
        val channelId = "lunaris_capture"
        if (Build.VERSION.SDK_INT >= 26) {
            val channel = NotificationChannel(channelId, "Lunaris screen capture", NotificationManager.IMPORTANCE_LOW)
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }
        val notification = Notification.Builder(this, channelId)
            .setContentTitle("Lunaris Chess")
            .setContentText("Захват экрана включён для тренировочного разбора")
            .setSmallIcon(android.R.drawable.ic_menu_view).build()
        if (Build.VERSION.SDK_INT >= 29) startForeground(7, notification, android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION)
        else startForeground(7, notification)
    }

    private fun startCapture() {
        val dm = resources.displayMetrics
        reader = ImageReader.newInstance(dm.widthPixels, dm.heightPixels, PixelFormat.RGBA_8888, 3)
        reader?.setOnImageAvailableListener({ source ->
            val image = source.acquireLatestImage() ?: return@setOnImageAvailableListener
            val now = System.currentTimeMillis()
            if (now - lastSavedAt < 1500L) { image.close(); return@setOnImageAvailableListener }
            if (frameBusy.compareAndSet(false, true)) {
                try {
                    val file = saveFrame(image)
                    lastSavedAt = now
                    lastFrameFile = file
                    status?.post { status?.text = "Захват работает · кадр сохранён" }
                } catch (_: Exception) {
                    status?.post { status?.text = "Кадр получен, но не удалось сохранить" }
                } finally { frameBusy.set(false); image.close() }
            } else image.close()
        }, null)
        display = projection?.createVirtualDisplay("LunarisTrainingCapture", dm.widthPixels, dm.heightPixels, dm.densityDpi,
            DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR, reader?.surface, null, null)
    }

    private fun saveFrame(image: Image): File {
        val plane = image.planes[0]
        val buffer = plane.buffer
        val pixelStride = plane.pixelStride
        val rowStride = plane.rowStride
        val rowPadding = rowStride - pixelStride * image.width
        val bitmap = Bitmap.createBitmap(image.width + rowPadding / pixelStride, image.height, Bitmap.Config.ARGB_8888)
        bitmap.copyPixelsFromBuffer(buffer)
        val cropped = Bitmap.createBitmap(bitmap, 0, 0, image.width, image.height)
        val file = File(cacheDir, "lunaris_latest_frame.jpg")
        FileOutputStream(file).use { cropped.compress(Bitmap.CompressFormat.JPEG, 82, it) }
        bitmap.recycle()
        cropped.recycle()
        return file
    }

    private fun showOverlay() {
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        val box = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(16, 12, 16, 12)
            setBackgroundColor(0xEE171923.toInt())
        }
        val title = TextView(this).apply {
            text = "LUNARIS CHESS · TRAINING"
            setTextColor(0xFFFFFFFF.toInt())
            textSize = 13f
        }
        status = TextView(this).apply {
            text = "Ожидание первого кадра…"
            setTextColor(0xFFB8C7D9.toInt())
            textSize = 11f
        }
        val snap = Button(this).apply {
            text = "Сохранить кадр доски"
            setOnClickListener {
                val f = lastFrameFile
                status?.text = if (f?.exists() == true) "Кадр экрана сохранён: ${f.name}" else "Подожди захвата первого кадра"
            }
        }
        val close = Button(this).apply { text = "Остановить захват"; setOnClickListener { stopSelf() } }
        box.addView(title)
        box.addView(status)
        box.addView(snap)
        box.addView(close)
        panel = box
        val type = if (Build.VERSION.SDK_INT >= 26) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else WindowManager.LayoutParams.TYPE_PHONE
        val params = WindowManager.LayoutParams(WindowManager.LayoutParams.WRAP_CONTENT, WindowManager.LayoutParams.WRAP_CONTENT,
            type, WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT).apply { gravity = Gravity.TOP or Gravity.END; x = 12; y = 120 }
        windowManager?.addView(box, params)
    }

    override fun onDestroy() {
        try { panel?.let { windowManager?.removeView(it) } } catch (_: Exception) {}
        display?.release()
        reader?.setOnImageAvailableListener(null, null)
        reader?.close()
        projection?.stop()
        super.onDestroy()
    }
    override fun onBind(intent: Intent?): IBinder? = null
}