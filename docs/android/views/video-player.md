<script setup>
import VideoDemo from '../../.vitepress/theme/VideoDemo.vue'
</script>

<TechnologyNav />

# Android Views video player

Lay out a PlayerView in XML, connect it to ExoPlayer in Java and remember where the viewer paused when the activity stops.

<!--@include: ../../.vitepress/flight.md-->

## Run the Java and XML example

<!--@include: ../../.vitepress/flight-android.md-->

Use compile SDK 36 or later. Save <a href="/flight.xml" download>flight.xml</a> under `res/layout` and <a href="/FlightActivity.java" download>FlightActivity.java</a> alongside your other activities. Change its package to your app’s namespace. Register `<activity android:name=".FlightActivity" />` inside the manifest’s `application` element. From an existing activity, call `startActivity(new android.content.Intent(this, FlightActivity.class))`.

## Lay out the controls

`PlayerView` draws the picture and supplies the playback controls. The button takes its measured height first. A weight of 1 gives the rest of the vertical space to the movie.

<<< @/public/flight.xml

## Connect and release the player

`onCreate` wires up the views once. Each `onStart` attaches a fresh player and prepares the local asset at the saved position. The jump button reads the current player field so it still works after a stop and restart.

<<< @/public/FlightActivity.java

When the activity stops, capture the time in milliseconds, detach the view and release the decoder. Android can save state before or after the stop, so `onSaveInstanceState` reads the live player when available. Returning restores the position and waits for Play.

## Try a shorter jump

What happens if you replace `seekTo(6000)` with `seekTo(6)`?

::: details Check your answer
Six milliseconds is only 0.006 seconds. The balloon appears at the beginning. The [web player](/web/video-player) uses seconds, so the same numeric value has a different meaning there.
:::
