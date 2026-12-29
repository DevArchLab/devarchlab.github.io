<script setup>
import ComposedLibrary from '../../.vitepress/theme/ComposedLibrary.vue'
</script>

<TechnologyNav />

# RecyclerView compositional layouts

Combine a horizontal reading queue, eight variable-height tiles and full-width book rows in one vertical feed. Switch between a waterfall and an aligned grid without changing the data.

<ComposedLibrary framework="RecyclerView" />

## See where the next tile starts

1. Choose **Waterfall** and **2 columns**. Arrakis is taller than Walden Pond. Ithaca fits below Walden Pond before Arrakis ends.
2. Choose **Aligned**. Ithaca and Thornfield now start at the same height. The gap under Walden Pond is the cost of sharing a row.
3. Switch back to **Waterfall**, expand **Walden Pond**, then try **3 columns**. Follow the tiles that move. The first book row still starts below the longest column.
4. Tap **Walden** in **All books**. ID `41` moves to the front of the shelf while the catalog order stays fixed. Remove every checkmark and add a book again.

<a href="/AndroidViews.zip" download>Download the Java and XML project</a> and select **Mixed layouts** in the app. See [project setup](./collection-table-views#run-the-java-and-xml-sample). The browser draws illustrations and places each tile in the shortest column. The app uses colored Android views and lets RecyclerView assign spans. Measurements and placement can differ after scrolling.

## Compose three adapters

The outer RecyclerView owns vertical scrolling. [ConcatAdapter](https://developer.android.com/reference/androidx/recyclerview/widget/ConcatAdapter) joins three adapters in order. A single shelf item contains the only nested RecyclerView, which scrolls horizontally.

| Outer position | Binding adapter | Local position | Width |
| --- | --- | --- | --- |
| 0 | `ShelfAdapter` | 0 | All columns |
| 1–8 | `SceneAdapter` | 0–7 | One column |
| 9–12 | `BookAdapter` | 0–3 | All columns |

For example, Walden is outer position `10` and catalog position `1`. The [book holder](./collection-table-views#bind-a-recycled-cell) uses position `1` to read its own adapter. Position `10` would be outside that four-book list.

<<< @/../examples/android-views/app/src/main/java/devarchlab/views/MixedLayout.java#sections

## Choose how rows span the grid

In waterfall mode, [StaggeredGridLayoutManager](https://developer.android.com/reference/androidx/recyclerview/widget/StaggeredGridLayoutManager) gives each column an independent end. The shelf and catalog call `fullWidth()` during binding. A full-span item waits for all columns to finish.

In aligned mode, [GridLayoutManager](https://developer.android.com/reference/androidx/recyclerview/widget/GridLayoutManager) asks for the span count at each **outer** position. Subtract the shelf count to test whether the position is inside the scene adapter. With three columns, the final two scenes leave an unused cell before the first full-width book.

<<< @/../examples/android-views/app/src/main/java/devarchlab/views/MixedLayout.java#managers

## Measure and expand tiles

The XML wrapper can stretch to the aligned row height while its colored child keeps its own height. In the waterfall, the wrapper fits its child.

<<< @/../examples/android-views/app/src/main/res/layout/scene.xml

`SceneTile` extends `TextView`. At a measured width of 160 dp, Arrakis targets roughly 222 dp and Walden Pond targets 131 dp. Expansion adds 84 dp. The text can demand more space, and the parent still sets the size constraints.

<<< @/../examples/android-views/app/src/main/java/devarchlab/views/SceneTile.java#size

The scene name identifies the expanded tile in this fixed set. Rebind the old and new tiles, then clear cached staggered span assignments so later tiles can change columns. This small demo favors visible reflow. For a long feed, measure the cost of invalidating spans before doing it on every tap.

<<< @/../examples/android-views/app/src/main/java/devarchlab/views/SceneAdapter.java#expand

## Update the shelf and catalog together

One queue drives two projections. `shelf()` follows queue order. `catalog()` follows book order and derives each checkmark. In Java, `remove(Integer.valueOf(id))` removes a value. Passing an `int` would invoke the overload that removes by index.

<<< @/../examples/android-views/app/src/main/java/devarchlab/views/LibraryState.java#queue

Create the horizontal manager and adapter once per shelf holder. When the queue changes, bind the new cards, hide the empty rail and scroll to the first card after the new list commits.

<<< @/../examples/android-views/app/src/main/java/devarchlab/views/MixedLayout.java#shelf

Compare the same screen in [Jetpack Compose](../mixed-layouts). Look for the equivalents of the horizontal manager, the staggered grid and the full-width book rows.
