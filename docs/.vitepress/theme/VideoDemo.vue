<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'

// #region playback
const video = ref<HTMLVideoElement | null>(null)
const eventName = ref('loading')
const position = ref(0)
const duration = ref(0)

function update(event?: Event) {
  const player = video.value
  if (!player) return
  position.value = player.currentTime
  duration.value = Number.isFinite(player.duration) ? player.duration : 0
  if (player.error) eventName.value = 'error'
  else if (!event) eventName.value = duration.value ? 'loadedmetadata' : 'loading'
  else if (event.type !== 'timeupdate') eventName.value = event.type
}

function jump() {
  if (video.value && duration.value > 6) video.value.currentTime = 6
}

onMounted(() => update())
// #endregion playback

// #region files
const picker = ref<HTMLInputElement | null>(null)
const filename = ref('')
let localURL = ''

function selectFile(file?: File) {
  const player = video.value
  if (!player || !picker.value) return
  player.pause()
  if (localURL) URL.revokeObjectURL(localURL)
  localURL = file ? URL.createObjectURL(file) : ''
  filename.value = file?.name ?? ''
  duration.value = position.value = 0
  eventName.value = 'loading'
  player.poster = file ? '' : '/balloon.jpg'
  player.src = localURL || '/balloon.mp4'
  picker.value.value = ''
}

onBeforeUnmount(() => {
  video.value?.pause()
  if (localURL) URL.revokeObjectURL(localURL)
})
// #endregion files
</script>

<template>
  <section class="demo" aria-label="Video playback exercise">
    <!-- #region player -->
    <video ref="video" controls playsinline preload="metadata"
      src="/balloon.mp4" poster="/balloon.jpg" :aria-label="filename || 'Silent balloon flight'"
      @loadedmetadata="update" @durationchange="update" @timeupdate="update"
      @playing="update" @waiting="update" @pause="update" @ended="update"
      @seeking="update" @seeked="update" @error="update" />
    <!-- #endregion player -->
    <div class="events">
      <span role="status">{{ eventName }}</span>
      <span>{{ position.toFixed(1) }} / {{ duration.toFixed(1) }} s</span>
    </div>
    <div class="actions">
      <button :disabled="duration <= 6 || eventName === 'error'" @click="jump">Jump to 6 s</button>
      <input hidden ref="picker" type="file" accept="video/*"
        @change="picker?.files?.length && selectFile(picker.files[0])" />
      <button @click="picker?.click()">Open local video</button>
      <button v-if="filename" @click="selectFile()">Restore sample</button>
      <small v-if="eventName === 'error'" role="alert">Cannot play this video. Try an H.264 MP4.</small>
      <small v-else>{{ filename || 'Balloon flight · 12 s · Silent' }}</small>
    </div>
  </section>
</template>

<style scoped>
.demo { border: 1px solid var(--vp-c-divider); border-radius: 14px; overflow: hidden }
video { display: block; width: 100%; aspect-ratio: 16 / 9; background: black }
.events, .actions { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; padding: 12px 16px }
.events { justify-content: space-between; background: var(--vp-c-bg-soft); font: 14px/1.5 monospace }
.events span:first-child { color: var(--vp-c-brand-1); font-weight: bold }
button { border: 1px solid var(--vp-c-divider); border-radius: 8px; padding: 8px 12px; min-height: 44px; font: 600 14px/1.4 system-ui }
button:first-child { color: white; background: #5543cf }
button:disabled { opacity: .5; cursor: default }
button:enabled:hover, button:focus-visible { outline: 2px solid var(--vp-c-brand-1); outline-offset: 2px }
small { color: var(--vp-c-text-2); font-size: 13px; overflow-wrap: anywhere }
</style>
