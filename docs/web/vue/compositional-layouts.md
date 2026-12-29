<script setup>
import VueLibrary from '../../.vitepress/theme/VueLibrary.vue'
import VueSources from '../../.vitepress/theme/VueSources.vue'
</script>

<p class="chapter">Web · Vue 3 · 02 · <a href="/ios/compositional-layouts.html">UIKit</a> · <a href="/ios/swiftui/mixed-layouts.html">SwiftUI</a> · <a href="/android/mixed-layouts.html">Android</a> · <a href="/web/compositional-layouts.html">H5</a></p>

# Vue 3 compositional layouts

Combine a horizontal shelf, a waterfall of eight landscapes and full-width book rows. Expand **Walden Pond** and watch Vue recompute where **Thornfield** lands.

<VueLibrary demo="composition" />

## Track the fourth tile

Choose **Waterfall** and **3 columns** with all scenes collapsed. Read the position above the atlas. Columns here count from 1 and the vertical position starts at the top of the atlas.

1. Walden Pond ends first. Thornfield fits below it in column 2.
2. Expand Walden Pond by 84 pixels. Ithaca now ends first, so Thornfield moves to column 3.
3. Switch to **Aligned**. Thornfield starts in column 1 beneath the tallest tile of the first row. Walden Pond stays expanded.

In the [H5 version](/web/compositional-layouts), JavaScript writes the tile styles to the DOM. Here a Vue computed value returns the coordinates and styles. A template binds them to the buttons.

## Pass a layout choice to the atlas

The parent owns the layout switch. The child receives `aligned` and keeps its own column choice and expanded scene. A scoped slot lets the parent read the child's calculated tiles. The readout uses `tiles[3]` for the fourth scene and adds 1 to its zero-based column.

<<< @/.vitepress/theme/VueLibrary.vue#atlas{vue}

## Measure the available width

The template ref `grid` points to the atlas container after mounting. Observe its width because the handbook sidebar can change the available space independently of the browser width. Below 480 pixels the default is two columns. Choosing a column count overrides the default. Disconnect the observer when the component unmounts.

<<< @/.vitepress/theme/StoryAtlas.vue#resize{ts}

## Compute the waterfall

Each element of `bottoms` holds the next free vertical position in one column. The waterfall chooses the smallest value. Aligned mode assigns columns in sequence and starts each new row at the largest value. The final container height excludes the trailing gap so the book rows can sit directly below the atlas.

<<< @/.vitepress/theme/StoryAtlas.vue#layout{ts}

The height uses each landscape's ratio with a minimum reference width of 120 pixels. Clicking a tile replaces the `shallowRef` with the original scene object or `null`. This keeps the identity comparison `expanded.value === scene` valid. The template binds each result with `:style="style"` and uses `scene.name` as its stable key.

## Connect the shelf and rows

Tap **Walden** in **All books**. ID 41 moves to the front of the shelf. Tap it again to remove it. Empty the queue and add a book back. The queue changes independently of the atlas, so the expanded scene stays open.

<<< @/.vitepress/theme/VueLibrary.vue#queue{ts}

The shelf renders one card for each queued book. Its horizontal scrolling is local to this section.

<<< @/.vitepress/theme/VueLibrary.vue#shelf{vue}

The full-width rows use the complete catalog. Each row reads its pressed state from the queue IDs.

<<< @/.vitepress/theme/VueLibrary.vue#catalog{vue}

A watcher scrolls to the first card when the leading ID changes. With `flush: 'post'`, Vue updates the shelf DOM before the watcher runs. Optional chaining handles the empty state, when there is no shelf to scroll.

<<< @/.vitepress/theme/VueLibrary.vue#scroll{ts}

## Predict the next position

Suppose three tiles end at y = 250, 148 and 194 pixels. The gap is 10 pixels. Where will tile four start before and after the middle tile grows by 84 pixels?

::: details Check your answer
The first three free positions are 260, 158 and 204. The waterfall starts tile four at 158 in column 2. Expansion changes the middle position to 242, so tile four moves to 204 in column 3. Aligned mode starts it at 260 in column 1 both times.
:::

## Run the Vue example

Reuse the files from [Collection and table views](/web/vue/collection-table-views) or download all four into the same folder as `App.vue` in a Vue 3 project with TypeScript support.

<VueSources />

```vue
<script setup lang="ts">
import VueLibrary from './VueLibrary.vue'
</script>

<template>
  <VueLibrary demo="composition" />
</template>
```
