<script setup>
import ComposedLibrary from '../../.vitepress/theme/ComposedLibrary.vue'
</script>

<p class="chapter">iOS · SwiftUI · 02 · <a href="/ios/compositional-layouts.html">UIKit</a> · <a href="/android/mixed-layouts.html">Android</a> · <a href="/web/compositional-layouts.html">H5</a> · <a href="/web/vue/compositional-layouts.html">Vue 3</a></p>

# SwiftUI mixed layouts

Combine a horizontal shelf, a waterfall grid and full-width rows. Expand Walden Pond and switch between **Waterfall** and **Aligned** to see how the next tile moves.

<ComposedLibrary framework="SwiftUI" />

## Compare the two layouts

Choose **three columns** and start with all scenes collapsed. Walden Pond is the shortest of the first three tiles, so Thornfield fits under it. Expand Walden Pond. Now Ithaca has space first and Thornfield moves to the right. Choose **Aligned** and the fourth tile returns to the left edge beneath the tallest tile in row one.

| Part of the screen | SwiftUI | Jetpack Compose |
| --- | --- | --- |
| Sideways shelf | Horizontal `ScrollView` and `LazyHStack` | `LazyRow` |
| Waterfall | Custom `WaterfallLayout` | `LazyVerticalStaggeredGrid` |
| Aligned grid | `LazyVGrid` | `LazyVerticalGrid` |
| Full-width rows | Siblings of the grid in a `LazyVStack` | Items spanning the full line |

In SwiftUI the outer scroll view owns vertical scrolling. The shelf scrolls sideways. The grid reports its full height to the stack so the book rows can start below it.

## Run the SwiftUI sample

<a href="/SwiftUILibrary.swift" download>Download SwiftUILibrary.swift</a> for an iOS 16+ SwiftUI app. If you added it in [Grids and lists](/ios/swiftui/grids-and-lists), reuse that file. Put `MixedLibraryDemo()` in your existing `WindowGroup`.

The native sample uses colored tiles with SF Symbols and starts with two columns. Choose three to reproduce the exercise. At accessibility text sizes it uses a single column to give labels more space. The browser shows the placement rule in pixels. The SwiftUI layout works in points and measures the actual text.

## Measure and place each tile

A SwiftUI `Layout` answers two questions. **How much space does the group need?** Then, **where does each child go inside the assigned bounds?** Both methods below use the same frame calculation.

1. Subtract the gaps and divide the remaining width among the columns.
2. Ask each child for its height at that width. A proposed height of `nil` lets the child choose its height.
3. Put the child in the shortest column, then advance that column’s bottom by its height and the gap.
4. Return the largest bottom edge, excluding the trailing gap. During placement, add the container’s origin to the local coordinates.

<<< @/public/SwiftUILibrary.swift#waterfall

This layout measures every child. The eight-tile atlas is intentionally small. An outer `LazyVStack` can defer the whole atlas, but it cannot make the custom layout lazy one tile at a time.

## Change a tile’s height

A tap updates the parent’s `expandedID` through a binding. The selected tile adds 84 points below its aspect-ratio box. The label can ask for more space if it wraps. Both layouts use the same scenes and keep their IDs stable.

<<< @/public/SwiftUILibrary.swift#tiles

## Add the shelf

The shelf receives the ordered books as input. It has its own horizontal scroll view and no second copy of the queue. Remove all the checked books to see the empty state.

<<< @/public/SwiftUILibrary.swift#shelf

## Assemble the screen

The parent owns the queue, column preference, expanded scene and layout choice. Switching the grid replaces one part of the screen. The book buttons stay full width because they sit outside that grid.

<<< @/public/SwiftUILibrary.swift#mixed

## Predict the next position

Suppose three columns end at y = 250, 148 and 194 points, with 10 points between tiles. Where does the fourth tile start? What happens if the middle tile grows by 84 points?

::: details Check your answer
The waterfall starts the fourth tile at `148 + 10 = 158` in the middle column. After expansion, the middle column ends at `232`, so the next tile starts at `194 + 10 = 204` on the right. An aligned grid starts its next row at `250 + 10 = 260` in both cases.
:::
