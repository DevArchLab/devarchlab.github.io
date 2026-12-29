<script setup>
import { computed } from 'vue'
import { useData, useRouter } from 'vitepress'
import { implementations, topics, topicLink } from '../lessons.mjs'

const { page } = useData()
const router = useRouter()
const platforms = [...new Set(implementations.map(item => item.platform))]
const path = computed(() => '/' + page.value.relativePath.replace(/\.md$/, ''))
const choices = computed(() => {
  const topic = topics.find(({ id }) =>
    implementations.some(item => topicLink(item, id) === path.value))
  if (!topic) return []
  return implementations.map(item => ({
    ...item, link: topicLink(item, topic.id)
  }))
})
</script>

<template>
  <nav class="technology" :class="{ compact: choices.length > 5 }" aria-label="Implementation">
    <a v-for="item in choices" :key="item.base" :href="item.link + '.html'"
      :aria-current="item.link === path ? 'page' : undefined"
      :title="item.platform + ' · ' + item.name + ' · ' + item.language">
      {{ item.name }}
      <small>{{ item.language }}</small>
    </a>
    <select aria-label="Implementation" @change="router.go($event.target.value + '.html')">
      <optgroup v-for="platform in platforms" :key="platform" :label="platform">
        <option v-for="item in choices.filter(choice => choice.platform === platform)"
          :key="item.base" :value="item.link" :selected="item.link === path">
          {{ item.name }} · {{ item.language }}
        </option>
      </optgroup>
    </select>
  </nav>
</template>

<style scoped>
.technology {
  display: flex;
  container-type: inline-size;
  margin-bottom: 24px;
  border-bottom: 1px solid var(--vp-c-divider);
}
.technology a {
  flex: 1 0 auto;
  padding: 7px 8px 12px;
  text-align: center;
  text-decoration: none;
  color: var(--vp-c-text-2);
  font-size: 14px;
  font-weight: 600;
  line-height: 1.5;
  border-bottom: 2px solid transparent;
  margin-bottom: -1px;
}
.technology small { display: block; font-size: 12px; font-weight: 400 }
.technology a:hover, .technology [aria-current] { color: var(--vp-c-brand-1) }
.technology [aria-current] { border-color: currentColor }
.technology select {
  display: none;
  width: 100%;
  padding: 10px;
  min-height: 44px;
  color: var(--vp-c-brand-1);
  font-weight: 600;
  font-size: 16px;
  background: var(--vp-c-bg-soft);
  border-radius: 8px;
  appearance: auto;
}
.technology :focus-visible { outline: 2px solid var(--vp-c-brand-1); outline-offset: 2px }
.compact a { display: none }
.compact select { display: block }
@container (max-width: 540px) {
  .technology a { display: none }
  .technology select { display: block }
}
</style>
