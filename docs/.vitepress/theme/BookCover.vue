<script setup>
defineProps({ id: { type: Number, required: true } })
</script>

<template>
  <svg class="cover" viewBox="0 0 90 124" aria-hidden="true">
    <g v-if="id === 40">
      <rect width="90" height="124" fill="#f6ad62"/>
      <circle cx="50" cy="64" r="26" fill="#ffe8aa"/>
      <path fill="#df6035" d="M0 59Q40 80 90 74V124H0"/>
      <path fill="#a5352a" d="M0 95Q60 86 90 60V124H0"/>
      <path fill="#4e2232" d="M0 87Q45 90 90 120V124H0"/>
      <text x="45" y="27" letter-spacing="3" fill="#472030">DUNE</text>
    </g>
    <g v-else-if="id === 41">
      <rect width="90" height="124" fill="#b5dfc3"/>
      <circle cx="30" cy="54" r="15" fill="#fff9cf"/>
      <path fill="#4c9989" d="M0 74L41 49L49 55L70 38L90 57V124H0"/>
      <path fill="#146760" d="M0 55L60 87L90 70V124H0"/>
      <path fill="#093f40" d="M0 88L18 44L36 88H26L39 106L67 88L76 59L90 85V124H0"/>
      <text x="45" y="28" fill="#123f3b">Walden</text>
    </g>
    <g v-else-if="id === 42">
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
</template>

<style scoped>
.cover text { text-anchor: middle; font: bold 18px Georgia, serif }
</style>
