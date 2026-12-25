<script setup>
import { computed, ref } from 'vue'

const books = [
  { id: 40, title: 'Dune', author: 'Frank Herbert' },
  { id: 41, title: 'Walden', author: 'Henry David Thoreau' },
  { id: 42, title: 'The Odyssey', author: 'Homer' },
  { id: 43, title: 'Jane Eyre', author: 'Charlotte Brontë' }
]
const table = ref(false)
const reversed = ref(false)
const selected = ref(books[2])
const shelf = computed(() => reversed.value ? [...books].reverse() : books)
const position = computed(() => shelf.value.findIndex(book => book.id === selected.value.id))
const key = computed(() => table.value ? 'row' : 'item')
</script>

<template>
  <section class="trace library" aria-label="Interactive UIKit reading list">
    <header>
      <strong>
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 4h5v16H4zM9 4h5v16H9zM15 5l4-1 3 15-4 1z"/></svg>
        Interactive demo
      </strong>
      <div class="choices" role="group" aria-label="View type">
        <button :aria-pressed="!table" @click="table = false">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z"/></svg>
          Collection
        </button>
        <button :aria-pressed="table" @click="table = true">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 5h1m4 0h13M3 12h1m4 0h13M3 19h1m4 0h13"/></svg>
          Table
        </button>
      </div>
    </header>
    <div class="board">
      <div class="shelf" :class="{ rows: table }" role="group" aria-label="Reading list">
        <button v-for="book in shelf" :key="book.id" :aria-pressed="selected.id === book.id"
          :aria-label="book.title + ' by ' + book.author" @click="selected = book">
          <svg class="cover" viewBox="0 0 90 124" aria-hidden="true">
            <g v-if="book.id === 40">
              <rect width="90" height="124" fill="#f6ad62"/>
              <circle cx="50" cy="64" r="26" fill="#ffe8aa"/>
              <path fill="#df6035" d="M0 59Q40 80 90 74V124H0"/>
              <path fill="#a5352a" d="M0 95Q60 86 90 60V124H0"/>
              <path fill="#4e2232" d="M0 87Q45 90 90 120V124H0"/>
              <text x="45" y="27" letter-spacing="3" fill="#472030">DUNE</text>
            </g>
            <g v-else-if="book.id === 41">
              <rect width="90" height="124" fill="#b5dfc3"/>
              <circle cx="30" cy="54" r="15" fill="#fff9cf"/>
              <path fill="#4c9989" d="M0 74L41 49L49 55L70 38L90 57V124H0"/>
              <path fill="#146760" d="M0 55L60 87L90 70V124H0"/>
              <path fill="#093f40" d="M0 88L18 44L36 88H26L39 106L67 88L76 59L90 85V124H0"/>
              <text x="45" y="28" fill="#123f3b">Walden</text>
            </g>
            <g v-else-if="book.id === 42">
              <rect width="90" height="124" fill="#233e76"/>
              <circle cx="46" cy="71" r="23" fill="#ffbe64"/>
              <path fill="#fff1ce" d="M46 46V79H21Q39 67 46 46M49 54L68 79H49"/>
              <path fill="#0e204f" d="M14 80Q50 86 76 79L61 94H29Z"/>
              <path v-for="n in 4" :key="n" :transform="'translate(0 ' + n * 10 + ')'"
                fill="#175595" stroke="#79cdea" d="M0 80q11-8 23 0t23 0t23 0t23 0v17H0"/>
              <text x="45" y="17" fill="#ffdb9a" style="font-size:10px">THE</text>
              <text x="45" y="35" fill="#fff1ce">Odyssey</text>
            </g>
            <g v-else>
              <rect width="90" height="124" fill="#622745"/>
              <path stroke="#d4ba8d" fill="none" d="M43 124Q44 87 20 63M44 112Q42 97 72 68"/>
              <path fill="#a6ac7c" d="M43 115Q8 116 10 88Q38 94 43 115M46 112Q54 96 82 96Q75 117 46 112M38 88Q29 67 48 60Q55 78 38 88"/>
              <path fill="#f6999b" d="M26 75Q7 79 9 54L19 60L24 48L29 58L37 53Q36 72 26 75M65 86Q46 73 63 59L67 68L80 59L78 72L87 74Q78 88 65 86"/>
              <text x="45" y="23" fill="#ffebcb">Jane</text>
              <text x="45" y="41" fill="#ffebcb">Eyre</text>
            </g>
            <path d="M4 0V124" stroke="#000" stroke-opacity=".13" stroke-width="2"/>
          </svg>
          <span v-if="table">{{ book.title }}<small>{{ book.author }}</small></span>
          <svg v-if="selected.id === book.id" class="check" viewBox="0 0 24 24" aria-hidden="true">
            <path d="m5 12 5 5 9-10"/>
          </svg>
        </button>
      </div>
      <div class="inspector">
        <div aria-live="polite" aria-atomic="true">
          <b>{{ table ? 'UITableView' : 'UICollectionView' }}</b>
          <div class="title">{{ selected.title }}</div>
          <div>{{ selected.author }}</div>
          <dl>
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
    <div class="readout">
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
.cover text { text-anchor: middle; font: bold 18px Georgia, serif }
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
