<p class="chapter">Foundations · 02</p>

# Code examples

Six small JavaScript programs follow one reading list. Run a diagram in your browser or step through the same functions in Node.js.

## Pick a question

| Question | Interactive lesson |
| --- | --- |
| Where does a 404 come from? | [Request lifecycle](/) |
| Who tells the button to change? | [MVC](/patterns/mvc) |
| How can the label follow the model? | [MVVM](/patterns/mvvm) |
| What changes when I go offline? | [Repository](/patterns/repository) |
| Which reads can skip storage? | [Cache-aside](/patterns/cache) |
| Who hears about a saved book? | [Publish–subscribe](/patterns/events) |

## Try UIKit in Swift

[Collection and table views](/ios/collection-table-views) shows the same books in a compact grid and a list. Select a book, reverse the order and follow its index path.

[Compositional layouts](/ios/compositional-layouts) combines a horizontal shelf, a waterfall grid and a vertical list. Resize a tile and compare how collection views and tables place the next one.

## Try SwiftUI

[Grids and lists](/ios/swiftui/grids-and-lists) uses `List` and `LazyVGrid` to show how a selection survives a change in layout or order.

[Mixed layouts and waterfall grids](/ios/swiftui/mixed-layouts) puts a horizontal shelf, a custom `Layout` and full-width rows in one scroll view. Expand a scene and compare its placement with an aligned grid.

## Try Jetpack Compose in Kotlin

[Grids and lists](/android/grids-and-lists) follows one book through sorting and switching between a grid and a list.

[Mixed layouts and waterfall grids](/android/mixed-layouts) combines a horizontal shelf, resizable tiles and full-width rows. Compare a staggered grid with an aligned grid using the same data.

## Try HTML5, CSS and JavaScript

[Collection and table views](/web/collection-table-views) switches between a CSS grid of covers and an HTML table. Reverse the books and track the selected ID.

[Compositional layouts](/web/compositional-layouts) combines a scrolling shelf, a waterfall and full-width rows. Compare JavaScript placement with CSS Grid, then download both demos as one offline HTML file.

## Try Vue 3 with TypeScript

[Collection and table views](/web/vue/collection-table-views) uses a typed selection and keyed rows. Follow the same book through a grid, a table and a change of order.

[Compositional layouts](/web/vue/compositional-layouts) uses a computed waterfall layout, a horizontal shelf and full-width rows. See how a change in one tile moves the next landscape.

## Run a trace

With Node.js 22 and a checkout of the [public repository](https://github.com/DevArchLab/devarchlab.github.io), run this command from the repository root. The examples use only built-in JavaScript features.

```sh
node --input-type=module -e '
  import { request } from "./examples/request.js"
  for (const [node, message] of request(42)) {
    console.log(["Client", "API", "Database"][node], message)
  }
'
```

Change `42` to `99`. The API will return a different status even though the request visits the same three components.

## Test a change

Run `npm test` to check all twelve scenarios. In [cache.js](https://github.com/DevArchLab/devarchlab.github.io/blob/main/examples/cache.js), try starting with a cached entry for book 41 instead of 42. Predict which test will fail before you run the suite again.
