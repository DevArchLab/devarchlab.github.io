<script setup>
import { onMounted, onUnmounted, ref } from 'vue'

defineProps({ demo: String, title: String })

// The example also runs as a standalone file. Keep scrolling in the handbook.
const frame = ref(null)
let observer
function fit() {
  observer?.disconnect()
  const body = frame.value.contentDocument?.body
  if (!body) return
  observer = new ResizeObserver(([entry]) => {
    frame.value.style.height = Math.ceil(entry.contentRect.height) + 'px'
  })
  observer.observe(body)
}
// A pre-rendered page can finish loading its iframe before Vue mounts.
onMounted(fit)
onUnmounted(() => observer?.disconnect())
</script>

<template>
  <iframe ref="frame" class="h5-demo" :src="'/H5Library.html?demo=' + demo" :title="title" @load="fit" />
</template>

<style scoped>
iframe { display: block; width: 100%; height: 480px; border: 0; color-scheme: light }
:global(.dark .h5-demo) { color-scheme: dark }
</style>
