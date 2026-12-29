<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { books, type Book, type BookId } from './books'
import BookCover from './BookCover.vue'
import StoryAtlas from './StoryAtlas.vue'

defineProps<{ demo?: 'collection' | 'composition' }>()

// #region selection
const view = ref<'grid' | 'table'>('grid')
const reversed = ref(false)
const selectedId = ref<BookId>(42)

const ordered = computed(() => reversed.value ? [...books].reverse() : books)
const index = computed(() => ordered.value.findIndex(book => book.id === selectedId.value))
const selected = computed(() => ordered.value[index.value])
const row = computed(() => view.value === 'grid' ? Math.floor(index.value / 2) : index.value)
// #endregion selection

// #region queue
const aligned = ref(false)
const queue = ref<Book[]>([books[2], books[0], books[3]])
const ids = computed(() => queue.value.map(book => book.id))

function toggle(book: Book) {
  queue.value = ids.value.includes(book.id)
    ? queue.value.filter(item => item.id !== book.id)
    : [book, ...queue.value]
}
// #endregion queue

// #region scroll
const shelf = ref<HTMLDivElement | null>(null)
watch(() => ids.value[0], () => {
  shelf.value?.scrollTo({ left: 0 })
}, { flush: 'post' })
// #endregion scroll
</script>

<template>
  <section v-if="demo !== 'composition'" class="demo vp-raw" aria-label="Vue reading list">
    <header>
      <strong>Reading list</strong>
      <!-- #region switch -->
      <div class="choices" role="group" aria-label="View">
        <button :aria-pressed="view === 'grid'" @click="view = 'grid'">Grid</button>
        <button :aria-pressed="view === 'table'" @click="view = 'table'">Table</button>
      </div>
      <!-- #endregion switch -->
    </header>
    <div class="reading">
      <!-- #region views -->
      <div v-if="view === 'grid'" class="grid" role="group" aria-label="Book covers">
        <button v-for="book in ordered" :key="book.id"
          :aria-label="book.title" :aria-pressed="selectedId === book.id"
          @click="selectedId = book.id">
          <BookCover :id="book.id" />
          <span v-if="selectedId === book.id" class="check" aria-hidden="true">✓</span>
        </button>
      </div>
      <table v-else aria-label="Library">
        <thead>
          <tr><th scope="col">Title</th><th scope="col">Author</th><th scope="col">ID</th></tr>
        </thead>
        <tbody>
          <tr v-for="book in ordered" :key="book.id" :class="{ chosen: book.id === selectedId }">
            <td>
              <button :aria-pressed="selectedId === book.id" @click="selectedId = book.id">
                {{ book.title }}
              </button>
            </td>
            <td>{{ book.author }}</td>
            <td>{{ book.id }}</td>
          </tr>
        </tbody>
      </table>
      <!-- #endregion views -->
      <div class="inspector">
        <div role="status">
          <b>{{ selected.title }}</b>
          <small>{{ selected.author }}</small>
          <dl>
            <dt>index</dt><dd>{{ index }}</dd>
            <dt>row</dt><dd>{{ row }}</dd>
            <template v-if="view === 'grid'">
              <dt>column</dt><dd>{{ index % 2 }}</dd>
            </template>
            <dt>selectedId</dt><dd>{{ selectedId }}</dd>
          </dl>
        </div>
        <button class="reverse" @click="reversed = !reversed">Reverse order</button>
      </div>
    </div>
    <footer>Keys in display order
      <div class="keys">
        <span v-for="book in ordered" :key="book.id" :class="{ chosen: book.id === selectedId }">
          {{ book.id }}
        </span>
      </div>
    </footer>
  </section>

  <section v-if="demo !== 'collection'" class="demo vp-raw" aria-label="Vue mixed layouts">
    <header>
      <strong>Mixed layouts</strong>
      <div class="choices" role="group" aria-label="Layout">
        <button :aria-pressed="!aligned" @click="aligned = false">Waterfall</button>
        <button :aria-pressed="aligned" @click="aligned = true">Aligned</button>
      </div>
    </header>
    <div class="library">
      <!-- #region shelf -->
      <strong>Up next · {{ queue.length }}</strong>
      <div v-if="queue.length" ref="shelf" class="shelf"
        role="group" tabindex="0" aria-label="Reading queue">
        <div v-for="book in queue" :key="book.id" class="pick">
          <BookCover :id="book.id" />
          <span>{{ book.title }}<small>{{ book.author }}</small></span>
        </div>
      </div>
      <small v-else>Select a book below to start a queue.</small>
      <!-- #endregion shelf -->

      <!-- #region atlas -->
      <StoryAtlas :aligned="aligned" :label="aligned ? 'Shared rows' : 'Shortest column'"
        v-slot="{ tiles }">
        <output v-if="tiles[3]">
          {{ tiles[3].scene.name }} · Column {{ tiles[3].col + 1 }} · y = {{ tiles[3].y }} px
        </output>
      </StoryAtlas>
      <!-- #endregion atlas -->

      <!-- #region catalog -->
      <strong>All books</strong>
      <div class="catalog">
        <button v-for="book in books" :key="book.id"
          :aria-pressed="ids.includes(book.id)" @click="toggle(book)">
          <span>{{ book.title }}<small>{{ book.author }}</small></span>
          <span aria-hidden="true">{{ ids.includes(book.id) ? '✓' : '+' }}</span>
        </button>
      </div>
      <!-- #endregion catalog -->
    </div>
    <footer>Queue IDs <output>{{ ids.join(' → ') || 'Empty' }}</output></footer>
  </section>
</template>

<style scoped>
.demo {
  --paper: var(--vp-c-bg, white);
  --soft: var(--vp-c-bg-soft, #f6f7fb);
  --line: var(--vp-c-divider, #e3e7ef);
  --accent: var(--vp-c-brand-1, #5543cf);
  --tint: var(--vp-c-brand-soft, #eeeaff);
  --muted: var(--vp-c-text-2, #515d72);
  container-type: inline-size;
  color: var(--vp-c-text-1, #192134);
  background: var(--paper);
  font: 14px/1.45 system-ui, sans-serif;
  border: 1px solid var(--line);
  border-radius: 16px;
  max-width: 780px;
  overflow: hidden;
  margin: 0 auto 24px;
}
.demo :deep(button) { padding: 0; background: none; border: 0; color: inherit; font: inherit; font-weight: 600; cursor: pointer; border-radius: 7px }
.demo :deep(:focus-visible) { outline: 2px solid var(--accent); outline-offset: 2px }
.demo :deep(.choices) { display: flex; padding: 3px; border-radius: 9px; background: var(--soft) }
.demo :deep(.choices button) { display: grid; place-items: center; padding: 7px 12px; font-size: 13px; color: var(--muted) }
.demo :deep(.choices button[aria-pressed=true]) { background: var(--paper); color: var(--accent); box-shadow: 0 1px 4px #14154625 }
.demo :deep(.choices svg) { width: 18px; height: 18px }
.demo :deep(.waterfall button) { color: white; border-radius: 12px }
.demo :deep(.waterfall svg) { display: block }
header, footer { display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center; gap: 8px; padding: 12px 3% }
header { border-bottom: 1px solid var(--line) }
footer { border-top: 1px solid var(--line); font-size: 13px }
small { display: block; color: var(--muted); font-weight: 400; font-size: 12px }
output, .keys { color: var(--accent); font: 600 12px/1.5 ui-monospace, monospace }
.keys { display: flex; gap: 5px }
.keys span { padding: 4px 7px; border-radius: 6px; border: 1px solid var(--line); color: var(--muted) }
.keys .chosen { border-color: currentColor }
.reading { display: grid; align-items: center; grid-template-columns: minmax(0, 1.4fr) minmax(150px, 1fr); gap: 6%; padding: 4%; background: var(--soft) }
.grid, table { background: var(--paper); border-radius: 12px; width: 100%; box-sizing: border-box }
.grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; place-items: center; padding: 14px }
.grid button { position: relative; padding: 6px; width: min(100%, 104px); box-sizing: border-box }
.grid button:hover, .grid [aria-pressed=true], .chosen, .keys .chosen { background: var(--tint); color: var(--accent) }
.grid [aria-pressed=true] { box-shadow: inset 0 0 0 2px var(--accent) }
.check { position: absolute; right: -6px; top: -6px; background: #614ee1; color: white; width: 22px; line-height: 22px; border-radius: 50%; border: 2px solid var(--paper) }
.cover { display: block; width: 100%; border-radius: 2px 5px 5px 2px; box-shadow: 0 3px 6px #17224130 }
.reading table { display: table; margin: 0; border-collapse: collapse; text-align: left; font-size: 13px }
.reading tr.chosen { background: var(--tint); color: var(--accent) }
th, td { padding: 7px; border-bottom: 1px solid var(--line); overflow-wrap: anywhere }
th { color: var(--muted); font-size: 12px }
td button { width: 100%; min-height: 44px; text-align: left }
.chosen button { text-decoration: underline }
.inspector b { font-size: 21px; letter-spacing: -.04em }
dl { display: grid; grid-template-columns: 1fr auto; gap: 10px; font: 13px ui-monospace, monospace; border-block: 1px solid var(--line); padding-block: 14px; margin: 14px 0 }
dd { margin: 0; text-align: right; color: var(--accent); font-weight: 700 }
.inspector button { background: var(--paper); padding: 10px 14px; border: 1px solid var(--line); color: var(--accent) }
.inspector button:hover { border-color: currentColor }
.library { padding: 3% }
.shelf { display: flex; gap: 12px; overflow-x: auto; padding: 10px 0; scroll-snap-type: x proximity; scrollbar-width: thin; scrollbar-color: var(--accent) transparent }
.pick { flex: 0 0 170px; padding: 10px; background: var(--soft); display: flex; align-items: center; gap: 12px; font-weight: 600; border-radius: 10px; scroll-snap-align: start }
.pick .cover { width: 42px; flex: none }
.atlas { margin: 16px 0 }
.atlas output { display: block; margin: 0 0 10px }
.catalog { margin-top: 8px }
.catalog button { display: flex; width: 100%; padding: 9px 0; align-items: center; justify-content: space-between; text-align: left; border-radius: 0; border-top: 1px solid var(--line) }
.catalog button:hover, td button:hover { color: var(--accent) }
.catalog [aria-hidden] { text-align: center; width: 22px; line-height: 22px; border-radius: 50%; background: var(--soft) }
.catalog [aria-pressed=true] [aria-hidden] { color: white; background: #614ee1 }
@container (max-width: 540px) {
  .reading { grid-template-columns: minmax(0, 1fr); gap: 14px }
  .grid { max-width: 290px; margin: auto }
  dl { margin: 10px 0; padding-block: 10px; gap: 8px }
  .demo :deep(.choices button) { padding: 7px; font-size: 12px }
  header { font-size: 13px }
  th, td { padding: 5px }
}
</style>
