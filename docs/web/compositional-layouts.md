<script setup>
import H5Demo from '../.vitepress/theme/H5Demo.vue'
</script>

<p class="chapter">Web · H5 · 02 · <a href="/ios/compositional-layouts.html">UIKit</a> · <a href="/ios/swiftui/mixed-layouts.html">SwiftUI</a> · <a href="/android/mixed-layouts.html">Android</a> · <a href="/web/vue/compositional-layouts.html">Vue 3</a></p>

# Compositional layouts

Combine a sideways shelf, a waterfall of eight landscapes and full-width book rows. Expand **Walden Pond**, then switch to **Aligned** to see how CSS Grid handles the same tile heights.

<H5Demo demo="composition" title="Interactive waterfall, aligned grid and reading queue" />

## Track the fourth tile

Choose **3** columns with every tile collapsed. Watch the readout above the atlas. Columns here are numbered from left to right starting at 1. The vertical coordinate `y` starts at zero at the top of the atlas.

1. **Waterfall** puts Thornfield below Walden Pond in column 2, the shortest column.
2. Tap **Walden Pond** to add 84 pixels. Ithaca now ends first, so Thornfield moves to column 3.
3. Choose **Aligned**. Thornfield starts a new row in column 1, below the tallest scene in the first row.

[Open the standalone demos](/H5Library.html#composition){target="_blank"} or <a href="/H5Library.html" download>download H5Library.html</a>. This is the same file as [Collection and table views](/web/collection-table-views). Open it directly in a browser and inspect the atlas buttons to see their dimensions.

## Give the shelf its own scroll direction

Each book keeps its width. When the cards no longer fit, only the shelf scrolls horizontally. The atlas and the book rows below it stay in the page's normal vertical flow.

<<< @/public/H5Library.html#shelf{css}

## Compare two placement rules

In aligned mode, CSS Grid gives each row the height of its tallest item. Shorter tiles leave space below them. In waterfall mode, JavaScript chooses the next open space in the shortest column. The containing block for those absolute coordinates is the relatively positioned atlas.

<<< @/public/H5Library.html#atlas{css}

## Find the shortest column

Keep one number per column. Each number is the next available vertical position, including a gap after the last tile. When two columns tie, `indexOf` picks the leftmost one.

<<< @/public/H5Library.html#waterfall{js}

Try `waterfall([250, 148, 194, 227], 3, 180, 10)` in the standalone page's browser console. The fourth position is `{ x: 190, y: 158 }`. Change 148 to 232 and it becomes `{ x: 380, y: 204 }`.

## Position tiles and reserve space

The scene data stores a height-to-width ratio. A minimum reference width of 120 pixels leaves room for labels on narrow screens. Expanding a scene changes one height, which can move every later tile.

Absolutely positioned children contribute no height to their parent. The waterfall reserves space down to the tallest column, minus its final gap. Without that step, the book rows would overlap the atlas. In aligned mode we clear the inline coordinates and let CSS Grid size the container.

<<< @/public/H5Library.html#layout{js}

## Respond to width changes

Resize the browser. Below 480 pixels of atlas width the default drops from three columns to two. Choosing a column count overrides that default. The observer ignores height-only changes because the layout itself writes the atlas height.

<<< @/public/H5Library.html#resize{js}

## Connect the book rows to the shelf

Tap **Walden** in **All books**. Its ID moves to the front of the queue. Remove every book to try the empty state. The queue and the expanded tile have separate state, so changing the shelf preserves the atlas layout.

<<< @/public/H5Library.html#queue{js}

## Predict a tie

Two columns each hold one 160-pixel tile. The gap is 10 pixels. Where do the next two tiles go if the third tile is 70 pixels tall?

::: details Check your answer
Both columns are ready at y = 170. The third tile takes the left column and advances its next free position to 250. The fourth takes the right column at y = 170. If the first tile grows by one pixel, the third tile goes right instead.
:::
