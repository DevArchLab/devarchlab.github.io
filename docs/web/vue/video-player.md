<script setup>
import VideoDemo from '../../.vitepress/theme/VideoDemo.vue'
import source from '../../.vitepress/theme/VideoDemo.vue?raw'
const download = 'data:text/plain;charset=utf-8,' + encodeURIComponent(source)
</script>

<TechnologyNav />

# Vue 3 video player

Use a typed template ref to seek. Let the video element report what happened, even when the viewer uses the browser’s own controls.

<!--@include: ../../.vitepress/flight.md-->

## Run the Vue example

Save <a :href="download" download="VideoDemo.vue">VideoDemo.vue</a> beside `App.vue` in a Vue 3 project with TypeScript support. Put the MP4 and <a href="/balloon.jpg" download>balloon.jpg</a> in `public/` at the site root. The image is the poster shown before playback.

```vue
<script setup lang="ts">
import VideoDemo from './VideoDemo.vue'
</script>

<template>
  <VideoDemo />
</template>
```

## Listen to the element

The same DOM events used in [plain JavaScript](../video-player) become Vue event bindings. The browser can pause playback independently of your buttons, so a boolean flipped on click can fall out of sync.

<<< @/.vitepress/theme/VideoDemo.vue#player{vue}

## Read time and request a seek

The template ref starts at `null`. Once mounted, read the element in case metadata arrived before Vue attached its listeners. A `timeupdate` refreshes the clock while leaving the last playback event visible.

<<< @/.vitepress/theme/VideoDemo.vue#playback{ts}

## Open a local file

The file picker gives the component a `File`. An object URL lets the video element read it locally. Resetting the picker lets you choose the same file again. [Revoke the URL](https://developer.mozilla.org/en-US/docs/Web/API/URL/revokeObjectURL_static) when switching sources or leaving the page.

<<< @/.vitepress/theme/VideoDemo.vue#files{ts}

Try opening a clip shorter than six seconds. Why does **Jump to 6 s** stay disabled?

::: details Check your answer
The demo clears the previous duration on every switch. It only enables the button when the new file has a finite duration greater than six seconds. Restoring the sample should enable it again.
:::
