<script setup>
import { implementations, topics, topicLink } from '../lessons.mjs'
import BookCover from './BookCover.vue'
import { books } from './books'
</script>

<template>
  <nav class="topics" aria-label="UI component lessons">
    <a v-for="topic in topics" :key="topic.id" :class="{ video: topic.id === 'video' }"
      :href="topicLink(implementations[0], topic.id) + '.html'">
      <div class="preview" aria-hidden="true">
        <div v-if="topic.id === 'collection'" class="books">
          <BookCover v-for="book in books" :key="book.id" :id="book.id" />
        </div>
        <div v-else-if="topic.id === 'composition'" class="tiles">
          <svg v-for="n in 6" :key="n" viewBox="0 0 90 100" preserveAspectRatio="xMidYMid slice">
            <circle cx="53" cy="39" r="17" fill="#fff3bb" />
            <path fill="currentColor" opacity=".54" d="M0 47L19 34 46 63 66 48 90 64V100H0Z" />
            <path fill="currentColor" d="M0 58Q30 81 90 50V100H0Z" />
            <path fill="none" stroke="#fff" opacity=".5" d="M12 70q21 7 55-4M20 77q18 4 37-1" />
          </svg>
        </div>
        <div v-else-if="topic.id === 'video'" class="film">
          <img src="/balloon.jpg" alt="" />
          <svg viewBox="0 0 48 48">
            <circle cx="24" cy="24" r="23" fill="#201f41cc" />
            <path fill="white" d="M19 14L35 24 19 34Z" />
          </svg>
        </div>
      </div>
      <div class="caption">
        <strong>{{ topic.text }} <span aria-hidden="true">→</span></strong>
        {{ topic.description }}
      </div>
    </a>
  </nav>
</template>

<style scoped>
.topics { container-type: inline-size; display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 290px), 1fr)); gap: 20px }
.topics a {
  display: block;
  border: 1px solid var(--vp-c-divider);
  border-radius: 16px;
  overflow: hidden;
  text-decoration: none;
  color: var(--vp-c-text-2);
  font-weight: 400;
  font-size: 15px;
  line-height: 1.6;
}
.topics a:hover, .topics a:focus-visible { border-color: var(--vp-c-brand-1) }
.topics strong {
  display: flex;
  justify-content: space-between;
  gap: 6px;
  color: var(--vp-c-text-1);
  font-size: 19px;
  letter-spacing: -.025em;
  line-height: 1.35;
  margin-bottom: 8px;
}
.topics a:hover strong, .topics span { color: var(--vp-c-brand-1) }
.caption { padding: 20px }
.preview { display: grid; place-items: center; background: var(--vp-c-bg-soft); height: 220px }
.film { display: grid; place-items: center; width: 86%; max-width: 280px }
.film > * { grid-area: 1 / 1 }
.film img { border-radius: 9px }
.film svg { width: 22%; max-width: 48px }
.books { display: grid; grid-template-columns: 62px 62px; gap: 10px 14px }
.cover { border-radius: 2px 5px 5px 2px; box-shadow: 0 3px 6px #17224130 }
.tiles { display: grid; grid-template-columns: repeat(3, 64px); gap: 7px; align-items: start }
.tiles svg { width: 100%; height: 106px; border-radius: 8px; background: #ffab6b; color: #973628 }
.tiles svg:nth-child(2) { height: 65px; background: #93d6c0; color: #125755 }
.tiles svg:nth-child(3) { height: 88px; background: #94b6f3; color: #254880 }
.tiles svg:nth-child(4) { height: 69px; background: #bfc887; color: #436346 }
.tiles svg:nth-child(5) { height: 110px; margin-top: -41px; background: #edafbc; color: #733856 }
.tiles svg:nth-child(6) { height: 87px; margin-top: -18px; background: #b9b5f3; color: #52438c }
@container (min-width: 600px) {
  .topics .video { grid-column: 1 / -1; display: grid; grid-template-columns: 1fr 1fr; align-items: center }
  .video .preview { height: auto; padding: 20px 0 }
}
@container (max-width: 599px) {
  .topics a { display: grid; grid-template-columns: 30% 1fr; font-size: 14px }
  .preview { height: auto; overflow: hidden; grid-template-columns: 100% }
  .books { transform: scale(.42) }
  .tiles { transform: scale(.34) }
  .caption { padding: 14px }
  .topics strong { font-size: 17px }
}
</style>
