<script setup lang="ts">
import { onMounted, onUnmounted, ref } from 'vue'
import library from './VueLibrary.vue?raw'
import atlas from './StoryAtlas.vue?raw'
import cover from './BookCover.vue?raw'
import books from './books.ts?raw'

const sources = {
  'VueLibrary.vue': library,
  'StoryAtlas.vue': atlas,
  'BookCover.vue': cover,
  'books.ts': books
}
const links = ref<Record<string, string>>({})
onMounted(() => {
  for (const [file, source] of Object.entries(sources)) {
    links.value[file] = URL.createObjectURL(new Blob([source], { type: 'text/plain' }))
  }
})
onUnmounted(() => Object.values(links.value).forEach(url => URL.revokeObjectURL(url)))
</script>

<template>
  <ul class="sources" aria-label="Download Vue source files">
    <li v-for="(_, file) in sources" :key="file">
      <a :href="links[file]" :download="file">{{ file }}</a>
    </li>
  </ul>
</template>

<style scoped>
.sources { display: flex; gap: 6px 18px; flex-wrap: wrap; list-style: none; padding: 0 }
.sources li { margin: 0; font-size: 14px }
</style>
