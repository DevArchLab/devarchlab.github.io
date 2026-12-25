<script setup>
import { computed, onBeforeUnmount, ref, watch } from 'vue'
import scenarios from './scenarios.js'

const props = defineProps({ lesson: { type: String, required: true } })
const scenario = computed(() => scenarios[props.lesson])
const alternate = ref(false)
const frames = computed(() => Array.from(scenario.value.run(alternate.value)))
const nodes = computed(() => scenario.value.nodes.map((node, i) =>
  i === 2 && alternate.value && scenario.value.alternate || node))
const step = ref(0)
function direction(index) {
  const from = frames.value[step.value - 1]?.[0]
  const to = frames.value[step.value][0]
  if (from === index - 1 && to === index) return 'forward'
  if (from === index && to === index - 1) return 'back'
}
const playing = ref(false)
const last = computed(() => step.value === frames.value.length - 1)
let timer

function pause() {
  clearInterval(timer)
  playing.value = false
}
function jump(index) {
  pause()
  step.value = index
}
function play() {
  if (playing.value) return pause()
  if (last.value) step.value = 0
  playing.value = true
  timer = setInterval(() => {
    step.value++
    if (last.value) pause()
  }, 1800)
}
watch(() => props.lesson, () => {
  alternate.value = false
  jump(0)
})
onBeforeUnmount(pause)

const paths = {
  screen: 'M3 3h18v13H3z M12 16v5 M7 21h10',
  server: 'M3 3h18v7H3z M3 14h18v7H3z M7 6.5h.5 M7 17.5h.5',
  db: 'M4 6a8 3.5 0 1 0 16 0a8 3.5 0 1 0-16 0v12a8 3.5 0 0 0 16 0V6 M4 12a8 3.5 0 0 0 16 0',
  layers: 'M2 7l10-5 10 5-10 5z M2 12l10 5 10-5 M2 17l10 5 10-5',
  book: 'M4 18V5q0-3 3-3h13v20H7a3 3 0 1 1 0-6h13 M9 6h7',
  reset: 'M3 11a9 9 0 1 1 2 7 M3 4v7h7',
  next: 'm8 5 7 7-7 7',
  prev: 'm16 5-7 7 7 7',
  flow: 'M3 3h7v7H3z M14 14h7v7h-7z M14 6h4v4 M10 18H6v-4'
}
</script>

<template>
  <section class="trace" aria-label="Interactive architecture diagram">
    <header>
      <strong><svg viewBox="0 0 24 24"><path :d="paths.flow"/></svg>Interactive demo</strong>
      <div class="choices" role="group" aria-label="Scenario">
        <button v-for="(choice, i) in scenario.choices" :key="choice"
          :aria-pressed="alternate === Boolean(i)" @click="alternate = Boolean(i); jump(0)">
          {{ choice }}
        </button>
      </div>
    </header>
    <div class="board">
      <template v-for="([icon, title, detail], i) in nodes" :key="title">
        <div v-if="i" class="edge" :class="direction(i)">
          <span>{{ scenario.labels[i-1] }}</span>
          <i></i><i></i>
        </div>
        <div class="unit" :class="['unit-' + i, { current: frames[step][0] === i }]">
          <svg viewBox="0 0 24 24" aria-hidden="true"><path :d="paths[icon]"/></svg>
          <b>{{ title }}</b>
          <small>{{ detail }}</small>
        </div>
      </template>
    </div>
    <div class="readout" aria-live="polite" aria-atomic="true">
      <span>Step {{ step + 1 }} / {{ frames.length }}</span>
      <div>{{ frames[step][1] }}</div>
    </div>
    <footer>
      <button class="play" @click="play">
        <svg viewBox="0 0 24 24" aria-hidden="true">
          <path fill="currentColor" stroke="none" :d="playing ? 'M5 4h5v16H5zM14 4h5v16h-5z' : 'M6 3l15 9-15 9z'"/>
        </svg>
        {{ playing ? 'Pause' : last ? 'Replay' : 'Play flow' }}
      </button>
      <button aria-label="Previous step" :disabled="!step" @click="jump(step-1)"><svg viewBox="0 0 24 24"><path :d="paths.prev"/></svg></button>
      <button aria-label="Next step" :disabled="last" @click="jump(step+1)"><svg viewBox="0 0 24 24"><path :d="paths.next"/></svg></button>
      <div class="progress" aria-hidden="true">
        <i v-for="n in frames.length" :key="n" :class="{ done: n <= step+1 }"></i>
      </div>
      <button aria-label="Reset flow" @click="jump(0)"><svg viewBox="0 0 24 24"><path :d="paths.reset"/></svg></button>
    </footer>
  </section>
</template>
