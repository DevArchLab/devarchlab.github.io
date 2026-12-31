package devarchlab.video

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.material3.Button
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.viewinterop.AndroidView
import androidx.lifecycle.compose.LifecycleStartEffect
import androidx.media3.common.MediaItem
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.ui.PlayerView

@Composable
fun FlightPlayer(modifier: Modifier = Modifier) {
    val context = LocalContext.current
    var position by rememberSaveable { mutableLongStateOf(0L) }
    var player by remember { mutableStateOf<ExoPlayer?>(null) }

    LifecycleStartEffect(context) {
        val engine = ExoPlayer.Builder(context).build()
        engine.setMediaItem(MediaItem.fromUri("asset:///balloon.mp4"), position)
        engine.prepare()
        player = engine
        onStopOrDispose {
            position = engine.currentPosition
            player = null
            engine.release()
        }
    }

    Column(modifier) {
        AndroidView(
            factory = { PlayerView(it) },
            modifier = Modifier.weight(1f).fillMaxWidth(),
            update = { it.player = player },
            onRelease = { it.player = null }
        )
        Button(onClick = { player?.seekTo(6000L) }, enabled = player != null) {
            Text("Jump to 6 s")
        }
    }
}
