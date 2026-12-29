<script setup>
import ComposedLibrary from '../.vitepress/theme/ComposedLibrary.vue'
</script>

<p class="chapter">Android · Compose · 02 · <a href="/ios/compositional-layouts.html">UIKit</a> · <a href="/ios/swiftui/mixed-layouts.html">SwiftUI</a> · <a href="/web/compositional-layouts.html">H5</a> · <a href="/web/vue/compositional-layouts.html">Vue 3</a></p>

# Mixed layouts and waterfall grids

Combine a horizontal shelf, eight resizable scenes and full-width book rows. Expand Walden Pond, then switch between **Waterfall** and **Aligned** to compare the gaps.

<ComposedLibrary framework="Compose" />

## Compare the same tiles

Select **three columns**. In Waterfall mode, Thornfield fits below Walden Pond while the taller Arrakis tile continues down the left. Expand Walden Pond and watch where Thornfield lands. In Aligned mode the next row always waits for the tallest tile in the preceding row.

| Layout decision | Waterfall | Aligned |
| --- | --- | --- |
| Vertical container | `LazyVerticalStaggeredGrid` | `LazyVerticalGrid` |
| Column count | `StaggeredGridCells.Fixed` | `GridCells.Fixed` |
| Where the next tile starts | Shortest available column | Next cell in row order |
| Shelf and book rows | `StaggeredGridItemSpan.FullLine` | `GridItemSpan(maxLineSpan)` |

The browser calculates the positions so you can inspect a tile’s column, height and vertical offset in pixels. The Kotlin sample lets Compose measure and place the tiles. Text, font scaling and density can change the exact sizes on a device.

## Run the Kotlin sample

<a href="/ReadingLibrary.kt" download>Download ReadingLibrary.kt</a> for a Kotlin Android app with Jetpack Compose and Material 3 enabled. If you already added the file from [Grids and lists](/android/grids-and-lists), use that copy. Import `devarchlab.library.MixedLibraryDemo` and place it inside your activity’s `setContent`.

```kotlin
Scaffold { padding ->
    MixedLibraryDemo(Modifier.padding(padding))
}
```

The native sample uses colored text tiles and starts with two columns. Use **Change** to switch to three. Give the demo bounded height, for example the body of a scaffold. The grid handles vertical scrolling.

## Keep one vertical scroll

The shelf occupies a full line. Its `LazyRow` scrolls sideways while the parent grid scrolls vertically. The scenes use one column each. The heading and each book row span all columns, so the list begins below the deepest column.

<<< @/public/ReadingLibrary.kt#staggered

Switch to the aligned grid and keep the same shelf, scene and row composables. The span callback reads `maxLineSpan`, so changing the column count keeps those wide items full width.

<<< @/public/ReadingLibrary.kt#aligned

## Size a tile before placing it

Subtract the gaps before dividing the remaining width. With 560 dp available, three columns and two 10 dp gaps, each tile is 180 dp wide. Walden Pond starts at roughly `180 × 0.82 = 148` dp high. Expanding it adds 84 dp. A minimum height still lets the text request more room.

<<< @/public/ReadingLibrary.kt#tile

The staggered layout places each item after measuring it. A change can move later items to different columns. An aligned grid keeps their column assignments, even when a shorter item leaves unused space beneath it.

## Queue state and keys

Tap **Walden** under All books. The shelf prepends ID `41` and the row keeps its key `book:41`. The inner shelf has its own key scope, so it can use `41` directly. Inside the outer grid, prefixes distinguish `scene:0`, `book:40` and the fixed items.

<<< @/public/ReadingLibrary.kt#shelf

The parent replaces the queue with a new list on every toggle. That publishes a state change to Compose. The expanded scene ID and column count also live above the layout switch.

<<< @/public/ReadingLibrary.kt#state

## Try an empty shelf

Remove every checked book. Switch layout, change the number of columns and add **Dune**. Which items need new keys?

::: details Check your answer
The shelf gains one item with key `40`. The full-width shelf container still has the key `shelf`. The catalog row keeps `book:40` and changes its selection, and all eight scene keys stay the same. Changing a tile’s height is a layout change, so its key stays the same too.
:::
