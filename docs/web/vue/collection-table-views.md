<script setup>
import VueLibrary from '../../.vitepress/theme/VueLibrary.vue'
import VueSources from '../../.vitepress/theme/VueSources.vue'
</script>

<p class="chapter">Web · Vue 3 · 01 · <a href="/ios/collection-table-views.html">UIKit</a> · <a href="/ios/swiftui/grids-and-lists.html">SwiftUI</a> · <a href="/android/grids-and-lists.html">Android</a> · <a href="/web/collection-table-views.html">H5</a></p>

# Vue 3 collection and table views

Select a book, switch from **Grid** to **Table** and reverse the order. Watch the highlighted key move while the TypeScript selection stays the same.

<VueLibrary demo="collection" />

## Follow a book by ID

Start with **The Odyssey**. Its key is 42 and its index is 2. Choose **Table**, then **Reverse order**. Key 42 moves to index 1. Switch back to **Grid** and find it in row 0, column 1. All three positions start at zero, and table rows exclude the header.

In the [H5 version](/web/collection-table-views), a click handler reads a string from `data-id` and updates the DOM. Here the template already has the book object. Clicking a title assigns its numeric ID to a Vue ref. Vue updates the pressed buttons, highlighted key and position readout together.

## Type the catalog

The four records in `books.ts` use `as const` to preserve their literal values. TypeScript derives a union of book records with `typeof books[number]`. Looking up the ID on that union gives `40 | 41 | 42 | 43`. Assigning 99 to the selection would fail type checking.

<<< @/.vitepress/theme/books.ts

## Compute the position

Inside `<script setup lang="ts">`, use `.value` to read and write a ref. Store the inputs that can change independently. Derive the order, index, selected record and row with `computed`. Copy the array before calling `reverse()` because it mutates its receiver.

<<< @/.vitepress/theme/VueLibrary.vue#selection{ts}

The catalog is fixed and every allowed ID is present. If you add filtering, `findIndex` can return −1. Handle that case before reading the title or calculating the row.

## Switch templates

Vue unwraps top-level refs in templates. The buttons write directly to `view`, whose type allows only `'grid'` or `'table'`.

<<< @/.vitepress/theme/VueLibrary.vue#switch{vue}

The grid uses cover buttons. The table uses column headings and a button in each title cell, so you can select a book with Enter or Space.

<<< @/.vitepress/theme/VueLibrary.vue#views{vue}

The `:key` tells Vue which element belongs to which book during a reorder. Switching the `v-if` branch replaces the grid with a table. Selection survives because `selectedId` lives in the parent component. Keys only identify siblings within their own list.

## Try another selection

Select **Dune** in the original order and reverse it. What values should the grid show?

::: details Check your answer
The order becomes 43, 42, 41, 40. Dune keeps ID 40 and moves to index 3, row 1, column 1. Storing index 0 as the selection would have selected Jane Eyre instead.
:::

## Run the Vue example

Download all four files into the same folder as `App.vue` in a Vue 3 project with TypeScript support. Both lessons share these files.

<VueSources />

Use this in `App.vue`. Omit the `demo` prop to show both lessons together.

```vue
<script setup lang="ts">
import VueLibrary from './VueLibrary.vue'
</script>

<template>
  <VueLibrary demo="collection" />
</template>
```

Continue to [compositional layouts and waterfall grids](/web/vue/compositional-layouts).
