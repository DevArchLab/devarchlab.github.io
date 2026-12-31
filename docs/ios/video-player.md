<script setup>
import VideoDemo from '../.vitepress/theme/VideoDemo.vue'
</script>

<TechnologyNav />

# UIKit video player

Embed a system player in a view controller. Let AVKit handle the playback controls and add one button that jumps to the middle of the flight.

<!--@include: ../.vitepress/flight.md-->

## Run the Swift example

Add <a href="/FlightController.swift" download>FlightController.swift</a> and the MP4 to an iOS 16+ UIKit app target. Set `window.rootViewController = FlightController()` before showing the window. If the button says **Missing balloon.mp4**, check the file name and target membership.

## Embed the player

`AVPlayer` loads the movie and keeps track of playback time. [AVPlayerViewController](https://developer.apple.com/documentation/avkit/avplayerviewcontroller) displays the picture and provides the play button and scrubber. The browser above uses HTML controls. The Swift example uses the system controls on iOS.

<<< @/public/FlightController.swift

Follow the containment calls in order. `addChild` establishes ownership, the stack places the child’s view above the button, and `didMove` finishes the transition. The stack fills the safe area so the picture can shrink when the device rotates.

## Seek without starting playback

`CMTime` stores a count and a timescale. Six seconds at 600 ticks per second is 3,600 ticks. The same timescale works for movies with different frame rates. The seek can finish asynchronously. Use its completion handler if another operation depends on the result.

Try calling `seek(to: .zero)` while paused. What would make the clip replay immediately?

::: details Check your answer
Call `play()` after the seek finishes successfully. Seeking alone leaves the player paused.
:::

Compare [how SwiftUI owns the player](./swiftui/video-player).
