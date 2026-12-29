<script setup>
import ReadingList from '../../.vitepress/theme/ReadingList.vue'
</script>

<p class="chapter">iOS · SwiftUI · 01 · <a href="/ios/collection-table-views.html">UIKit</a> · <a href="/android/grids-and-lists.html">Android</a> · <a href="/web/collection-table-views.html">H5</a> · <a href="/web/vue/collection-table-views.html">Vue 3</a></p>

# SwiftUI grids and lists

Show the same four books in a two-column grid and a list. Select a book, switch layouts and reverse the order to see what SwiftUI needs to remember.

<ReadingList framework="SwiftUI" />

## Follow the selection

Start with **The Odyssey**. It has ID `42` and occupies index `2`. In the grid that puts it at row `1`, column `0`. Choose **List**, then **Reverse order**. The book moves to index `1` and stays selected.

Two pieces make that work. Each book has a stable ID, and the parent view owns the selected ID. If you stored index `2` instead, reversing the array would put the checkmark on Walden.

| Goal | SwiftUI | Jetpack Compose |
| --- | --- | --- |
| Display a vertical grid | `ScrollView` with `LazyVGrid` | `LazyVerticalGrid` |
| Display scrolling rows | `List` | `LazyColumn` |
| Identify a book | `Identifiable.id` | `items(key = …)` |
| Keep selection above both branches | Parent `@State` | Parent `rememberSaveable` |

The last row compares where state lives. SwiftUI’s `@State` lasts for the lifetime of the owning view’s identity. The sample starts with its default selection when that view is created again with a new identity.

## Run the SwiftUI sample

<a href="/SwiftUILibrary.swift" download>Download SwiftUILibrary.swift</a> and add it to an iOS 16+ SwiftUI app target. Both lessons share this file. Use `ReadingListDemo()` as the content of your existing `WindowGroup`. The browser illustrates the grid with covers. The native example uses title and author text so it needs no image assets.

## Give books stable IDs

The ID belongs to the book. Reversing the order produces a different sequence of the same IDs. The starting queue is used in the second lesson.

<<< @/public/SwiftUILibrary.swift#books

## Share a book button

The button receives the current selection and an action. In this lesson a tap selects one book. In the next lesson the same button toggles queue membership. The accessibility identifier uses the book ID so it follows the book through a reorder.

<<< @/public/SwiftUILibrary.swift#card

## Switch containers

The picker writes to `grid` through `$grid`, a binding to the parent’s state. The grid branch needs a vertical scroll view. The list already scrolls on its own. Each branch reads the same `selectedID`, and the grid drops to one column at accessibility text sizes.

<<< @/public/SwiftUILibrary.swift#reading

## Try an adaptive grid

Replace the `columns` declaration with `let columns = [GridItem(.adaptive(minimum: 144), spacing: 10)]`. If the grid has 460 points of usable width, where does the book at index `2` appear?

::: details Check your answer
Three columns need at least `3 × 144 + 2 × 10 = 452` points. The third book fits at row 0, column 2. The selected ID stays the same. For an app that supports very large text, keep the one-column fallback from the original example.
:::

Continue to [mixed layouts and waterfall grids](/ios/swiftui/mixed-layouts) to measure and place views in a custom layout.
