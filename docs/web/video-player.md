<script setup>
import VideoDemo from '../.vitepress/theme/VideoDemo.vue'
</script>

<TechnologyNav />

# H5 video player

Use the browser’s built-in controls, then add a JavaScript button that seeks to a specific time in the flight.

<!--@include: ../.vitepress/flight.md-->

## Run the HTML example

Save <a href="/Flight.html" download>Flight.html</a> beside `balloon.mp4` and open the HTML file in a browser. This smaller example uses a fixed source. It keeps the jump button and event readout so you can experiment without a build step.

<<< @/public/Flight.html{html}

## Follow the events

The `controls` attribute provides playback and scrubbing. `playsinline` asks mobile browsers to keep the movie in the page. `preload="metadata"` hints that the browser can fetch the duration before Play.

| Browser event | What to check |
| --- | --- |
| `loadedmetadata` | The duration is known. Enable the jump if the clip extends past six seconds. |
| `playing` | Playback has started or resumed. |
| `waiting` | Playback needs more data. A viewer may still want to play. |
| `seeking` and `seeked` | The position is changing, then the seek completes. |
| `ended` | The playhead reached the end. |

## Try a relative seek

Assigning [currentTime](https://developer.mozilla.org/en-US/docs/Web/API/HTMLMediaElement/currentTime) requests an absolute position in seconds. How would you move forward six seconds from wherever you paused and stop at the end of this file?

::: details Check your answer
Use `video.currentTime = Math.min(video.currentTime + 6, video.duration)` once the duration is available. Pause at eight seconds first. The target is twelve seconds. Update the button label to **Skip ahead 6 s**.
:::

Compare [the Vue component](./vue/video-player) to see how the demo opens a local file and cleans up after it.
