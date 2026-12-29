<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref, shallowRef } from 'vue'
import { books } from './books'

const props = defineProps<{ label: string; aligned: boolean }>()
const scenes = [
  { name: 'Arrakis', book: 40, ratio: 1.39, art: 'desert', colors: ['#eb7840', '#ffd090', '#fff1b5', '#cc4728', '#812634', '#351930'] },
  { name: 'Walden Pond', book: 41, ratio: .82, art: 'lake', colors: ['#65bcaa', '#ffefbd', '#fff5c0', '#39867c', '#135b5c', '#073838'] },
  { name: 'Ithaca', book: 42, ratio: 1.08, art: 'sea', colors: ['#326dc4', '#ffc891', '#ffdc88', '#3378ad', '#144b8f', '#102850'] },
  { name: 'Thornfield', book: 43, ratio: 1.26, art: 'house', colors: ['#874971', '#ffc1ac', '#ffe4bd', '#8d4365', '#53284e', '#271937'] },
  { name: 'Concord', book: 41, ratio: .76, art: 'forest', colors: ['#b9be83', '#fde695', '#fff3b1', '#70814e', '#415b40', '#132e30'] },
  { name: 'Caladan', book: 40, ratio: 1.12, art: 'lake', colors: ['#5255a7', '#e9bdc2', '#ffda98', '#575696', '#34346b', '#171937'] },
  { name: 'The Moors', book: 43, ratio: .94, art: 'forest', colors: ['#d86449', '#ffcf8b', '#ffebb5', '#ad4d47', '#722f41', '#3d1c34'] },
  { name: 'Aegean Sea', book: 42, ratio: 1.32, art: 'sea', colors: ['#349ba1', '#c1eadd', '#fff0b5', '#228692', '#0b5967', '#0a3147'] }
]
type Scene = typeof scenes[number]

// #region resize
const grid = ref<HTMLDivElement | null>(null)
const width = ref(600)
const override = ref<number | null>(null)
const columns = computed(() => override.value ?? (width.value < 480 ? 2 : 3))
let observer: ResizeObserver | undefined
onMounted(() => {
  if (!grid.value) return
  observer = new ResizeObserver(([entry]) => { width.value = entry.contentRect.width })
  observer.observe(grid.value)
})
onUnmounted(() => observer?.disconnect())
// #endregion resize

// #region layout
const expanded = shallowRef<Scene | null>(null)
const layout = computed(() => {
  const gap = 10
  const w = (width.value - gap * (columns.value - 1)) / columns.value
  const bottoms = Array<number>(columns.value).fill(0)
  let rowTop = 0
  const tiles = scenes.map((scene, index) => {
    const col = props.aligned ? index % columns.value : bottoms.indexOf(Math.min(...bottoms))
    if (props.aligned && col === 0) rowTop = Math.max(...bottoms)
    const y = props.aligned ? rowTop : bottoms[col]
    const h = Math.round(Math.max(120, w) * scene.ratio) + (expanded.value === scene ? 84 : 0)
    bottoms[col] = y + h + gap
    return { scene, col, y, h, style: {
      left: col * (w + gap) + 'px', top: y + 'px', width: w + 'px', height: h + 'px'
    }}
  })
  return { tiles, height: Math.max(...bottoms) - gap }
})
// #endregion layout
const active = computed(() => layout.value.tiles.find(tile => tile.scene === expanded.value))
</script>

<template>
  <div class="atlas">
    <div class="toolbar">
      <strong>Story atlas</strong>
      <small>{{ label }}</small>
      <div class="choices" role="group" aria-label="Atlas columns">
        <button v-for="n in [2, 3]" :key="n" :aria-pressed="columns === n"
          :aria-label="n + ' columns'" @click="override = n">
          <svg viewBox="0 0 20 16" aria-hidden="true">
            <rect v-for="i in n" :key="i" :x="(i - 1) * 21 / n" y="1" :width="21 / n - 2" height="14" rx="1.5"/>
          </svg>
        </button>
      </div>
    </div>
    <slot :tiles="layout.tiles" />
    <div ref="grid" class="waterfall" :style="{ height: layout.height + 'px' }">
      <button v-for="{scene, style} in layout.tiles" :key="scene.name"
        :style="style" :aria-pressed="expanded === scene"
        :aria-label="scene.name + ', ' + books.find(book => book.id === scene.book)?.title"
        @click="expanded = expanded === scene ? null : scene">
        <svg viewBox="0 0 200 200" preserveAspectRatio="xMidYMid slice" aria-hidden="true">
          <defs>
            <linearGradient :id="'sky-' + scene.art + scene.book" x2="0" y2="1">
              <stop :stop-color="scene.colors[0]"/><stop offset=".7" :stop-color="scene.colors[1]"/>
            </linearGradient>
          </defs>
          <rect width="200" height="200" :fill="'url(#sky-' + scene.art + scene.book + ')'"/>
          <circle :cx="scene.art === 'lake' ? 65 : 123" cy="68" :r="scene.art === 'desert' ? 38 : 24" :fill="scene.colors[2]"/>
          <g v-if="scene.art === 'desert'">
            <path :fill="scene.colors[3]" d="M0 78Q48 110 98 100T200 76V200H0"/>
            <path :fill="scene.colors[4]" d="M0 134Q68 90 114 111T200 118V200H0"/>
            <path :fill="scene.colors[5]" d="M0 120Q62 156 116 133T200 112V200H0"/>
            <path stroke="#ffdb95" fill="none" d="M30 138Q85 161 152 126M32 144Q81 168 162 125"/>
          </g>
          <g v-else-if="scene.art === 'sea'">
            <path :fill="scene.colors[3]" d="M0 90L40 79L73 102L151 96L200 73V200H0"/>
            <path fill="#fff3d6" d="M102 49V111H64Q94 90 102 49M106 63L133 111H106"/>
            <path :fill="scene.colors[5]" d="M56 112Q100 119 142 112L130 127H70Z"/>
            <path v-for="n in 7" :key="n" :fill="scene.colors[n % 2 + 4]" stroke="#c9eff3" stroke-width=".6"
              :transform="'translate(0 ' + n * 12 + ')'" d="M0 109q13-9 26 0t26 0t26 0t26 0t26 0t26 0t26 0t26 0v22H0"/>
          </g>
          <g v-else>
            <path :fill="scene.colors[3]" d="M0 82L24 65L42 80L65 56L106 92L144 64L200 92V200H0"/>
            <path :fill="scene.colors[4]" d="M0 70L89 110L122 97L200 83V200H0"/>
            <g v-if="scene.art === 'lake'">
              <path :fill="scene.colors[3]" d="M0 104H200V200H0"/>
              <path stroke="#ffe2ae" stroke-width="1.6" d="M52 108h31m-42 5h35m-20 6h38m-48 6h28m-19 7h35m-20 7h11"/>
            </g>
            <g v-if="scene.art === 'house'" :fill="scene.colors[5]">
              <path d="M61 114V76L75 61L89 76H109V67L123 53L139 67V114Z"/>
              <path stroke="#ffc981" stroke-width="4" d="M72 83v8m10-8v8m14-8v8m22-9v8m10-8v8m-5-22v7"/>
            </g>
            <path :fill="scene.colors[5]" d="M0 111Q57 155 124 119T200 110V200H0"/>
            <path v-for="x in [15,31,45,158,178,191]" :key="x" :fill="scene.colors[5]"
              :transform="'translate(' + x + ' 142) scale(' + (.6 + (x % 7) / 9) + ')'"
              d="M0-75L-12-39H-7L-17-17H-11L-21 0H21L11-17H17L7-39H12Z"/>
          </g>
        </svg>
        <span class="zoom" aria-hidden="true">{{ expanded === scene ? '−' : '+' }}</span>
        <span class="name">{{ scene.name }}</span>
      </button>
    </div>
    <div class="hint" role="status">
      <template v-if="active">{{ active.scene.name }} · Column {{ active.col + 1 }} · y = {{ active.y }} px · height = {{ active.h }} px</template>
      <template v-else-if="aligned">Tap a scene to make it taller. Compare the next row’s starting height.</template>
      <template v-else>Tap a scene to make it taller. Watch which column fills next.</template>
    </div>
  </div>
</template>

<style scoped>
.toolbar { display: flex; align-items: center; gap: 8px; margin-bottom: 12px; flex-wrap: wrap }
.toolbar strong { font-size: 16px }
.toolbar small, .hint { color: var(--vp-c-text-2); font-size: 12px; line-height: 1.5 }
.toolbar .choices { margin-left: auto }
.toolbar .choices svg { fill: currentColor; stroke: none }
.waterfall { position: relative }
.waterfall button { position: absolute; overflow: hidden; color: white; border-radius: 12px; container-type: inline-size }
.waterfall svg { width: 100%; height: 100%; stroke: none }
.waterfall button::after { content: ''; position: absolute; inset: 0; background: linear-gradient(transparent 53%, #070d24ad) }
.name { position: absolute; z-index: 1; bottom: 9px; left: 8%; right: 6%; text-align: left; font: 600 clamp(12px, 12cqw, 23px)/1.1 Georgia, serif }
.zoom { position: absolute; right: 8px; top: 8px; background: #10163266; width: 23px; border-radius: 50%; font: 18px/23px sans-serif }
.waterfall button:hover .zoom, .waterfall button[aria-pressed=true] .zoom { background: white; color: #192134 }
.hint { margin-top: 10px }
@media (prefers-reduced-motion: no-preference) {
  .waterfall, .waterfall button { transition: top .28s, left .28s, width .28s, height .28s }
}
@container (max-width: 86px) {
  .name { left: 4px; right: 4px; font-family: var(--vp-font-family-base); letter-spacing: -.03em; overflow-wrap: anywhere }
}
@container (max-width: 400px) {
  .toolbar small { width: 100%; order: 1 }
}
</style>
