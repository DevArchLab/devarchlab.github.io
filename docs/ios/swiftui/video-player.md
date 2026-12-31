<script setup>
import VideoDemo from '../../.vitepress/theme/VideoDemo.vue'
</script>

<TechnologyNav />

# SwiftUI video player

Keep one AVPlayer alive while SwiftUI redraws the screen. Use VideoPlayer for transport controls and a separate button to seek.

<!--@include: ../../.vitepress/flight.md-->

## Run the Swift example

Add <a href="/FlightView.swift" download>FlightView.swift</a> and the MP4 to an iOS 16+ SwiftUI app target. Put `FlightView()` inside your existing `WindowGroup`. Check target membership if the missing-file message appears.

<<< @/public/FlightView.swift

## Keep the playhead across redraws

[VideoPlayer](https://developer.apple.com/documentation/avkit/videoplayer) draws the movie and system controls. Its `AVPlayer` owns the playhead. Constructing a new player inside `body` could replace it whenever an unrelated state change redraws the view.

Here, `@State` stores the player for this view identity. The task creates it on first appearance. When the view disappears, `pause()` stops playback without rewinding. If the same view returns, the nil check preserves its position. A new identity starts fresh.

## Change the destination

`CMTime(seconds: 6, preferredTimescale: 600)` represents six seconds. The [Android version](/android/video-player) expresses the same position as 6,000 milliseconds.

Change `seconds` to `3`. Pause, jump, then rotate the device. Where should the balloon be?

::: details Check your answer
It should stay left of the sun, one quarter of the way through the clip. Rotation can change the layout while the same player keeps its position.
:::
