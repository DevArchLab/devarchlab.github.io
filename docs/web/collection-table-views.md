<script setup>
import H5Demo from '../.vitepress/theme/H5Demo.vue'
</script>

<p class="chapter">Web · H5 · 01 · <a href="/ios/collection-table-views.html">UIKit</a> · <a href="/ios/swiftui/grids-and-lists.html">SwiftUI</a> · <a href="/android/grids-and-lists.html">Android</a> · <a href="/web/vue/collection-table-views.html">Vue 3</a></p>

# Collection and table views

Pick a cover, switch to **Table** and reverse the order. Follow the same book through a CSS grid and a native HTML table.

<H5Demo demo="collection" title="Interactive HTML book grid and table" />

## Follow the selection

Start with **The Odyssey**. In the two-column grid it has index 2, row 1 and column 0. Choose **Table**, then **Reverse order**. The title moves to row 1 and keeps ID 42. All positions here start at zero and exclude the table header.

[Open the standalone demos](/H5Library.html){target="_blank"} or <a href="/H5Library.html" download>download H5Library.html</a>. Open the saved file directly in a browser. Both lessons use the HTML, CSS, JavaScript and inline SVG in that file. You can edit it and refresh without running a server.

## Choose the HTML structure

Use a collection of buttons when someone is browsing covers. Use a table when they need to compare values across columns. Each heading describes the cells below it. The title button lets a keyboard user select a book with Enter or Space.

<<< @/public/H5Library.html#containers

The grid splits the available width equally after subtracting the gap. The table lets the browser size columns across all rows. The sample uses the HTML `hidden` attribute to switch containers and a `[hidden]` CSS rule to keep the grid's display style from overriding it.

<<< @/public/H5Library.html#grid{css}

## Give books stable IDs

Copy the array so reversing this view leaves the catalog in the [waterfall demo](/web/compositional-layouts) in its original order. Both arrays can share the same book objects because we only change their positions.

<<< @/public/H5Library.html#books{js}

## Create the covers and rows

Each pass through the array creates a cover button and a table row. Both buttons carry the same `data-id`. The file's `element()` helper creates an element and assigns plain text with `textContent`. The `cover()` helper adds the illustration.

<<< @/public/H5Library.html#render{js}

## Handle a click once

Click a sail on the cover. The event starts inside the SVG and bubbles up to the reading panel. One listener finds the enclosing button with `closest()`. HTML data attributes contain strings, so convert the ID to a number before comparing it with the model.

The `$` helper is shorthand for `document.querySelector`. Updating the pressed state in place keeps keyboard focus on the button you selected.

<<< @/public/H5Library.html#selection{js}

## Switch views and reverse order

Switching containers only changes visibility and the readout. Reversing the array rebuilds the two small views. The listener stays attached to their parent. For a large catalog, rebuilding every row would be expensive. This example creates every button up front, unlike a reusable UIKit cell.

<<< @/public/H5Library.html#switch{js}

## Try three columns

In the downloaded file, change `repeat(2, …)` to `repeat(3, …)`. What else must change for the readout to match the grid?

::: details Check your answer
Use `Math.floor(index / 3)` for the row and `index % 3` for the column. In the original order, The Odyssey moves to row 0, column 2. Its ID stays 42.
:::

Continue to [compositional layouts and waterfall placement](/web/compositional-layouts).
