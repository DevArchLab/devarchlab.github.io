package devarchlab.video;

import android.app.Activity;
import android.os.Bundle;
import androidx.media3.common.MediaItem;
import androidx.media3.exoplayer.ExoPlayer;
import androidx.media3.ui.PlayerView;

public class FlightActivity extends Activity {
    private PlayerView screen;
    private ExoPlayer player;
    private long position;

    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        setContentView(R.layout.flight);
        screen = findViewById(R.id.screen);
        if (state != null) position = state.getLong("position");
        findViewById(R.id.jump).setOnClickListener(view -> {
            if (player != null) player.seekTo(6000);
        });
    }

    @Override protected void onStart() {
        super.onStart();
        player = new ExoPlayer.Builder(this).build();
        screen.setPlayer(player);
        player.setMediaItem(MediaItem.fromUri("asset:///balloon.mp4"), position);
        player.prepare();
    }

    @Override protected void onSaveInstanceState(Bundle state) {
        super.onSaveInstanceState(state);
        state.putLong("position", player == null ? position : player.getCurrentPosition());
    }

    @Override protected void onStop() {
        position = player.getCurrentPosition();
        screen.setPlayer(null);
        player.release();
        player = null;
        super.onStop();
    }
}
