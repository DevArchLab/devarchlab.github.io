<script setup>
import VideoDemo from '../.vitepress/theme/VideoDemo.vue'
</script>

<TechnologyNav />

# Jetpack Compose video player

Host Media3’s PlayerView in Compose. Give the player a lifetime tied to the visible screen and keep its position when the screen stops.

<!--@include: ../.vitepress/flight.md-->

## Run the Kotlin example

<!--@include: ../.vitepress/flight-android.md-->

Use a Compose app with Material 3, compile SDK 37, Android Gradle Plugin 9.1 or later and JVM target 17. Add `implementation("androidx.lifecycle:lifecycle-runtime-compose:2.11.0")` for the lifecycle effect. Copy <a href="/FlightPlayer.kt" download>FlightPlayer.kt</a> into your source folder and call it inside `setContent`. The scaffold keeps the controls clear of the system bars.

```kotlin
androidx.compose.material3.Scaffold { padding ->
    devarchlab.video.FlightPlayer(Modifier.padding(padding))
}
```

Import `androidx.compose.ui.Modifier` and `androidx.compose.foundation.layout.padding` in the activity.

## Separate the view from the player

`AndroidView` creates the same widget as the [Java and XML example](./views/video-player). Its `factory` builds the view and `update` attaches the current player. Pressing the button asks that player to seek to 6,000 milliseconds.

<<< @/public/FlightPlayer.kt

## Save the playhead

`LifecycleStartEffect` prepares the video when the screen starts. The effect survives ordinary recomposition. On stop or disposal it saves the position, clears the player reference and releases the decoder.

Why use `rememberSaveable` for the position and `remember` for the player?

::: details Check your answer
The position is a number Android can save. A player owns resources tied to the running app. After a stop, create a new player at the saved time. Try leaving the app at six seconds and returning. The balloon should be paused over the sun.
:::
