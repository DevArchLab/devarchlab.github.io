<script setup>
import { computed, ref } from 'vue'
import BookCover from './BookCover.vue'
import { books } from './books'

const props = defineProps({ framework: { type: String, default: 'UIKit' } })
const gridAndList = computed(() => props.framework !== 'UIKit')
const table = ref(false)
const reversed = ref(false)
const selected = ref(books[2])
const shelf = computed(() => reversed.value ? [...books].reverse() : books)
const position = computed(() => shelf.value.findIndex(book => book.id === selected.value.id))
const views = {
  UIKit: ['UICollectionView', 'UITableView'],
  SwiftUI: ['LazyVGrid', 'List'],
  RecyclerView: ['GridLayoutManager', 'LinearLayoutManager'],
  Compose: ['LazyVerticalGrid', 'LazyColumn']
}
const key = computed(() => table.value ? 'row' : 'item')
</script>

<template>
  <section class="trace library" :aria-label="'Interactive ' + framework + ' reading list'">
    <header>
      <strong>
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 4h5v16H4zM9 4h5v16H9zM15 5l4-1 3 15-4 1z"/></svg>
        Interactive demo
      </strong>
      <div class="choices" role="group" aria-label="View type">
        <button :aria-pressed="!table" @click="table = false">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z"/></svg>
          {{ gridAndList ? 'Grid' : 'Collection' }}
        </button>
        <button :aria-pressed="table" @click="table = true">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 5h1m4 0h13M3 12h1m4 0h13M3 19h1m4 0h13"/></svg>
          {{ gridAndList ? 'List' : 'Table' }}
        </button>
      </div>
    </header>
    <div class="board">
      <div class="shelf" :class="{ rows: table }" role="group" aria-label="Reading list">
        <button v-for="book in shelf" :key="book.id" :aria-pressed="selected.id === book.id"
          :aria-label="book.title + ' by ' + book.author" @click="selected = book">
          <BookCover :id="book.id" />
          <span v-if="table">{{ book.title }}<small>{{ book.author }}</small></span>
          <svg v-if="selected.id === book.id" class="check" viewBox="0 0 24 24" aria-hidden="true">
            <path d="m5 12 5 5 9-10"/>
          </svg>
        </button>
      </div>
      <div class="inspector">
        <div aria-live="polite" aria-atomic="true">
          <b>{{ views[framework][table ? 1 : 0] }}</b>
          <div class="title">{{ selected.title }}</div>
          <div>{{ selected.author }}</div>
          <dl v-if="gridAndList">
            <dt>{{ framework === 'RecyclerView' ? 'position' : 'index' }}</dt><dd>{{ position }}</dd>
            <dt>row</dt><dd>{{ table ? position : Math.floor(position / 2) }}</dd>
            <template v-if="!table">
              <dt>column</dt><dd>{{ position % 2 }}</dd>
            </template>
            <dt>{{ framework === 'Compose' ? 'item key' : 'book.id' }}</dt><dd>{{ selected.id }}</dd>
          </dl>
          <dl v-else>
            <dt>indexPath.section</dt><dd>0</dd>
            <dt>indexPath.{{ key }}</dt><dd>{{ position }}</dd>
            <dt>book.id</dt><dd>{{ selected.id }}</dd>
          </dl>
        </div>
        <button @click="reversed = !reversed">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M7 20V4l-4 4m4-4 4 4M17 4v16l-4-4m4 4 4-4"/></svg>
          Reverse order
        </button>
      </div>
    </div>
    <div v-if="gridAndList" class="readout">
      <span v-if="framework === 'SwiftUI'">Button</span>
      <span v-else>onClick</span>
      <div>{{ framework === 'SwiftUI' ? 'selectedID' : 'selectedId' }} = book.id → {{ selected.id }}</div>
    </div>
    <div v-else class="readout">
      <span>{{ table ? 'didSelectRowAt' : 'didSelectItemAt' }}</span>
      <div>books[indexPath.{{ key }}] → books[{{ position }}]</div>
    </div>
  </section>
</template>

<style scoped>
.library header { flex-wrap: wrap }
.library .board {
  grid-template-columns: 1fr 1fr;
  gap: 7%;
  padding: 24px 6%;
}
.shelf {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 12px;
  padding: 16px;
  border-radius: 20px;
  background: var(--vp-c-bg);
  border: 1px solid var(--vp-c-divider);
  box-shadow: 0 6px 16px #1026540e;
}
.shelf button { position: relative; padding: 5px; min-width: 0 }
.shelf button:hover, .shelf [aria-pressed=true] { background: var(--vp-c-brand-soft) }
.shelf [aria-pressed=true] { box-shadow: inset 0 0 0 2px var(--vp-c-brand-1) }
.library .cover {
  width: min(100%, 90px); height: auto; border-radius: 2px 5px 5px 2px;
  stroke: none; box-shadow: 0 3px 5px #10163433;
}
.library .check {
  position: absolute;
  right: -6px; top: -6px;
  width: 23px; height: 23px;
  border-radius: 50%;
  background: var(--ink); color: white;
  border: 2px solid var(--vp-c-bg); stroke-width: 3;
}
.rows { grid-template-columns: 1fr; gap: 4px; padding: 10px }
.rows button { text-align: left; justify-content: start; line-height: 1.4; padding: 9px; gap: 12px }
.rows small { display: block; color: var(--vp-c-text-2); font-weight: 400 }
.rows .cover { width: 36px; flex-shrink: 0 }
.inspector { color: var(--vp-c-text-2); font-size: 14px; line-height: 1.6 }
.inspector b { font: 600 14px var(--vp-font-family-mono); color: var(--vp-c-brand-1) }
.inspector .title { font-size: 23px; font-weight: 700; letter-spacing: -.04em; color: var(--vp-c-text-1); margin-top: 10px }
.inspector dl {
  display: grid; grid-template-columns: 1fr auto; gap: 12px;
  font: 13px var(--vp-font-family-mono); margin: 18px 0;
  padding-block: 16px; border-block: 1px solid var(--vp-c-divider);
}
.inspector dd { color: var(--vp-c-brand-1); font-weight: 700; text-align: right; margin: 0 }
.inspector button { color: var(--vp-c-brand-1); padding: 9px 15px; border: 1px solid var(--vp-c-divider); background: var(--vp-c-bg) }
.inspector button:hover { border-color: currentColor }
.library .readout { font: 13px var(--vp-font-family-mono); flex-wrap: wrap; min-height: 56px }
@container (max-width: 520px) {
  .library .board { grid-template-columns: 1fr; gap: 16px; padding: 16px }
  .shelf, .inspector { width: 100%; max-width: 310px; margin: auto }
  .inspector .title { font-size: 20px; margin-top: 2px }
  .inspector dl { margin: 10px 0; padding-block: 10px; gap: 8px }
  .library .readout { font-size: 12px; flex-direction: column; gap: 6px; align-items: start }
}
</style>
