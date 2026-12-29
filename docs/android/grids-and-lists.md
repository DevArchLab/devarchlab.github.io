<script setup>
import ReadingList from '../.vitepress/theme/ReadingList.vue'
</script>

<p class="chapter">Android · Compose · 01 · <a href="/ios/collection-table-views.html">UIKit</a> · <a href="/ios/swiftui/grids-and-lists.html">SwiftUI</a> · <a href="/web/collection-table-views.html">H5</a> · <a href="/web/vue/collection-table-views.html">Vue 3</a></p>

# Grids and lists

Switch between a two-column grid and a list. Select a book, reverse the order and see which values still identify the same book.

<ReadingList framework="Compose" />

## Follow one book

Select **The Odyssey**. In the grid, its index is `2`. With two columns, integer division gives row `2 / 2 = 1` and the remainder gives column `2 % 2 = 0`. Switch to **List** and the same index puts it in row `2`. All positions start at zero.

Now choose **Reverse order**. The Odyssey moves to index `1` and keeps its ID, `42`. If you had stored the selected index, Walden would now appear selected.

| What you want | Compose API | In the sample |
| --- | --- | --- |
| Multiple cards across | `LazyVerticalGrid` | `GridCells.Fixed(2)` |
| One book per row | `LazyColumn` | One card fills the row |
| Identity across moves | `items(key = …)` | Each book’s ID |
| Selection across layouts | `rememberSaveable` | One shared `selectedId` |

## Run the Kotlin sample

<a href="/ReadingLibrary.kt" download>Download ReadingLibrary.kt</a> and add it to a Kotlin Android app with Jetpack Compose and Material 3 enabled. Both Android lessons use this file. It includes the data, controls and composables. The browser uses illustrated covers and the Android sample uses text cards.

In your activity, import `devarchlab.library.ReadingListDemo` and call it inside your existing `setContent`. If you use a Material 3 scaffold, pass its padding through so the content clears the system bars.

```kotlin
Scaffold { padding ->
    ReadingListDemo(Modifier.padding(padding))
}
```

## Give each item a key

A book ID is unique in this catalog. A title could repeat, and an index changes when you reorder the list. Use the ID for both the layout key and your selection.

<<< @/public/ReadingLibrary.kt#catalog

## Share one card

`BookCard` receives the current selection and a callback. It draws the author under the title and lets the parent decide what a tap does. In the next lesson the same card adds or removes a book from a queue.

<<< @/public/ReadingLibrary.kt#book

## Keep selection stable

Both branches read the same three state values. Changing the layout replaces the lazy container, but the state is declared above the branch. The key tracks an item within its own container. The shared `selectedId` keeps the selection when switching containers.

<<< @/public/ReadingLibrary.kt#basic

## Try an adaptive grid

Replace `GridCells.Fixed(2)` with `GridCells.Adaptive(minSize = 144.dp)`. Predict how many columns fit in 460 dp of available grid width with a 10 dp gap.

::: details Check your answer
Three columns need at least `3 × 144 + 2 × 10 = 452` dp. Four would need 606 dp. The book at index 2 is now in row 0, column 2. If the available width changes again, its ID still identifies it.
:::

Continue to [mixed layouts and waterfall grids](/android/mixed-layouts) to put a horizontal shelf, staggered tiles and full-width rows on one screen.
