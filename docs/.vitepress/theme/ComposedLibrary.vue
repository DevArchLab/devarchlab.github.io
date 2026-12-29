<script setup>
import { computed, ref } from 'vue'
import StoryAtlas from './StoryAtlas.vue'
import BookCover from './BookCover.vue'
import { books } from './books'

const props = defineProps({ framework: { type: String, default: 'UIKit' } })
const compareGrids = computed(() => props.framework !== 'UIKit')
const recycler = computed(() => props.framework === 'RecyclerView')
const swiftUI = computed(() => props.framework === 'SwiftUI')
const alternate = ref(false)
const table = computed(() => !compareGrids.value && alternate.value)
const aligned = computed(() => compareGrids.value && alternate.value)
const gridName = computed(() => {
  if (recycler.value) return aligned.value ? 'GridLayoutManager' : 'StaggeredGridLayoutManager'
  if (swiftUI.value) return aligned.value ? 'LazyVGrid' : 'WaterfallLayout'
  if (compareGrids.value) return aligned.value ? 'LazyVerticalGrid' : 'LazyVerticalStaggeredGrid'
  return (table.value ? 'Table footer' : 'Section 1') + ' · Waterfall'
})
const queue = ref([42, 40, 43])
const queued = computed(() => queue.value.map(id => books.find(book => book.id === id)))
const changed = ref(null)

function toggle(id) {
  changed.value = id
  queue.value = queue.value.includes(id)
    ? queue.value.filter(other => other !== id)
    : [id, ...queue.value]
}
</script>

<template>
  <section class="trace composition" aria-label="Reading queue demo">
    <header>
      <strong>
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m2 7 10-5 10 5-10 5zM2 12l10 5 10-5M2 17l10 5 10-5"/></svg>
        Mixed layouts
      </strong>
      <div class="choices" role="group" :aria-label="compareGrids ? framework + ' grid layout' : 'UIKit implementation'">
        <button :aria-pressed="!alternate" @click="alternate = false">{{ compareGrids ? 'Waterfall' : 'Collection' }}</button>
        <button :aria-pressed="alternate" @click="alternate = true">{{ compareGrids ? 'Aligned' : 'Table' }}</button>
      </div>
    </header>
    <div class="board">
      <div class="library">
        <div v-if="queue.length || !table" class="caption">
          Up next · {{ queue.length }}
          <small v-if="recycler">LinearLayoutManager</small>
          <small v-else-if="compareGrids">{{ swiftUI ? 'LazyHStack' : 'LazyRow' }}</small>
          <small v-else>{{ table ? 'Table header' : 'Section 0' }}</small>
        </div>
        <div v-if="queue.length" class="rail" role="group" tabindex="0"
          :aria-label="'Up next: ' + queued.map(book => book.title).join(', ')" :key="queue[0]">
          <div v-for="book in queued" :key="book.id" class="pick">
            <BookCover :id="book.id" />
            <div>{{ book.title }}<small>{{ book.author }}</small></div>
          </div>
        </div>
        <div v-else class="empty">{{ table ? 'Empty queue. Table header removed.' : 'Select a book below to start a queue.' }}</div>
        <template v-for="part in table ? ['list', 'atlas'] : ['atlas', 'list']" :key="part">
          <StoryAtlas v-if="part === 'atlas'" :aligned="aligned" :label="gridName" />
          <div v-else class="catalog">
            <div class="caption">All books
              <small v-if="recycler">{{ aligned ? 'SpanSizeLookup' : 'setFullSpan(true)' }}</small>
              <small v-else-if="swiftUI">LazyVStack</small>
              <small v-else-if="compareGrids">{{ aligned ? 'maxLineSpan' : 'FullLine' }}</small>
              <small v-else>Section {{ table ? 0 : 2 }}</small>
            </div>
            <button v-for="book in books" :key="book.id" :aria-pressed="queue.includes(book.id)"
              @click="toggle(book.id)">
              <span>{{ book.title }}<small>{{ book.author }}</small></span>
              <svg viewBox="0 0 24 24" aria-hidden="true">
                <path :d="queue.includes(book.id) ? 'm5 12 5 5 9-10' : 'M5 12h14M12 5v14'"/>
              </svg>
            </button>
          </div>
        </template>
      </div>
      <div v-if="compareGrids" class="inspect" aria-live="polite" aria-atomic="true">
        <strong>{{ aligned ? 'Shared row heights' : 'Independent columns' }}</strong>
        <div class="note">{{ aligned
          ? 'The next row starts below the tallest tile in this row.'
          : 'Each tile starts in the shortest column. The book rows span the full width below the tallest column.' }}</div>
        <div class="label">Queue IDs in display order</div>
        <div class="ids">
          <span v-for="id in queue" :key="id" :class="{ updated: id === changed }">{{ id }}</span>
          <span v-if="!queue.length">Empty</span>
        </div>
      </div>
      <div v-else class="inspect" aria-live="polite" aria-atomic="true">
        <strong>{{ table ? 'Two snapshots' : 'One snapshot' }}</strong>
        <div class="note">{{ table
          ? 'The header collection owns the shelf. The table owns the rows and places the atlas in its footer.'
          : 'The shelf, eight scenes and rows share a snapshot. Each appearance has its own ID.' }}</div>
        <div class="label">{{ table ? 'Header collection' : 'Section 0 · Shelf' }}</div>
        <div class="ids">
          <span v-for="id in queue" :key="id" :class="{ updated: id === changed }">
            {{ table ? id : 'card(' + id + ')' }}
          </span>
          <span v-if="!queue.length">Empty</span>
        </div>
        <div v-if="!table" class="label">Section 1 · Atlas · scene(0) … scene(7)</div>
        <div class="label">{{ table ? 'Table rows' : 'Section 2 · List' }}</div>
        <div class="ids">
          <span v-for="book in books" :key="book.id" :class="{ updated: book.id === changed }">
            {{ table ? book.id : 'row(' + book.id + ')' }}
          </span>
        </div>
      </div>
    </div>
    <div class="readout" role="status">
      <template v-if="compareGrids && changed !== null">
        <span>{{ framework === 'Compose' ? 'book:' : 'book.id = ' }}{{ changed }}</span>
        <div>{{ queue.includes(changed) ? 'Added to' : 'Removed from' }} the shelf. The row keeps its {{ framework === 'Compose' ? 'key' : 'ID' }}.</div>
      </template>
      <template v-else-if="changed !== null">
        <span>{{ queue.includes(changed) ? 'Insert' : 'Delete' }} {{ table ? changed : 'card(' + changed + ')' }}</span>
        <div>Reconfigure {{ table ? 'row ' + changed : 'row(' + changed + ')' }} to update its checkmark.</div>
      </template>
      <template v-else><span>Try it</span> Tap Walden to add it to the front of the queue.</template>
    </div>
  </section>
</template>

<style scoped>
.composition header { flex-wrap: wrap }
.composition .board {
  padding: 16px;
  grid-template-columns: minmax(0, 1fr);
  gap: 18px;
}
.library {
  background: var(--vp-c-bg);
  padding: 16px;
  border: 1px solid var(--vp-c-divider);
  border-radius: 18px;
  box-shadow: 0 5px 14px #16274f0e;
}
.caption, .catalog button { display: flex; align-items: center; justify-content: space-between }
.caption { font-size: 15px; font-weight: 650; gap: 8px }
.caption small, .label, .empty { font-size: 12px; color: var(--vp-c-text-2); font-weight: 500 }
.empty { padding: 12px 0 }
.rail {
  display: flex; overflow-x: auto; gap: 12px; align-items: center;
  padding: 10px 0; scroll-snap-type: x proximity;
  scrollbar-width: thin; scrollbar-color: var(--vp-c-brand-1) transparent;
}
.rail .cover {
  width: 42px; flex: none; height: auto; stroke: none;
  border-radius: 2px 5px 5px 2px; box-shadow: 0 2px 4px #10163433;
}
.pick { display: flex; align-items: center; gap: 12px; flex: 0 0 36%; padding: 10px; background: var(--vp-c-bg-soft); border-radius: 10px; min-width: 178px; scroll-snap-align: start }
.pick, .catalog span { font-size: 14px; font-weight: 600; line-height: 1.4; text-align: left }
.pick small, .catalog small { display: block; color: var(--vp-c-text-2); font-weight: 400 }
.catalog, .atlas { margin-top: 18px }
.inspect { padding: 0 8px }

.rail:focus-visible { outline: 2px solid var(--vp-c-brand-1) }
.catalog button { padding-block: 8px; width: 100%; min-height: 44px; border-radius: 0; border-top: 1px solid var(--vp-c-divider) }
.catalog button:first-of-type { margin-top: 8px }
.catalog button:hover { color: var(--vp-c-brand-1) }
.catalog button svg { color: var(--vp-c-text-2); width: 21px; height: 21px; padding: 2px }
.catalog button[aria-pressed=true] svg { background: var(--ink); color: white; border-radius: 50%; stroke-width: 2.5 }
.inspect strong { font-size: 19px; letter-spacing: -.03em }
.note { margin-top: 8px; color: var(--vp-c-text-2); font-size: 14px; line-height: 1.6 }
.label { margin: 18px 0 6px; font-weight: 650 }
.ids { display: flex; flex-wrap: wrap; gap: 6px }
.ids span {
  padding: 5px 7px; background: var(--vp-c-bg); border: 1px solid var(--vp-c-divider);
  font: 12px var(--vp-font-family-mono); border-radius: 6px;
}
.ids .updated { color: var(--vp-c-brand-1); border-color: currentColor }
@container (max-width: 520px) {
  .composition .board { padding: 8px }
  .library { padding: 10px }
  .label { margin-top: 12px }
}
</style>
