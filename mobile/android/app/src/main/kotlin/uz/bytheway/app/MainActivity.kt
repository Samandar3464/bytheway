package uz.bytheway.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createPushChannel()
    }

    /** Firebase'ning o'z kanali ekranga chiqmaydi, taklif muddati esa bir necha daqiqa. */
    private fun createPushChannel() {
        val channel =
            NotificationChannel(
                PUSH_CHANNEL_ID,
                getString(R.string.push_channel_name),
                NotificationManager.IMPORTANCE_HIGH,
            )
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }

    private companion object {
        /** Backend xabarni shu nom bilan yuboradi. */
        const val PUSH_CHANNEL_ID = "trip_updates"
    }
}
