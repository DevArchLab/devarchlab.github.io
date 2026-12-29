<script setup>
import ComposedLibrary from '../.vitepress/theme/ComposedLibrary.vue'
</script>

<p class="chapter">iOS · UIKit · 02 · <a href="/ios/swiftui/mixed-layouts.html">SwiftUI</a> · <a href="/android/mixed-layouts.html">Android</a> · <a href="/web/compositional-layouts.html">H5</a> · <a href="/web/vue/compositional-layouts.html">Vue 3</a></p>

# Compositional layouts

Combine a horizontal shelf, a waterfall grid and a vertical list. Tap a landscape to make it taller, then switch between two and three columns.

<ComposedLibrary />

## Build a waterfall

In a regular grid every item in the next row starts below the tallest item in the previous row. A **waterfall** (also called masonry) gives each column its own bottom edge. The next tile goes to the shortest column, with ties going to the first one.

Choose **three columns**. The first three tiles start at the top. Walden Pond is the shortest, so Thornfield fits directly below it while Arrakis is still running down the left. Expand Walden Pond. Watch Thornfield move to the right, then tap Walden Pond again to restore the original layout.

| Order | Collection mode | Table mode |
| --- | --- | --- |
| Top | Horizontal shelf in section 0 | Horizontal collection in the header |
| Middle | Custom waterfall group in section 1 | Self-sizing book rows in section 0 |
| Bottom | List layout in section 2 | Waterfall in a full-width footer |

<a href="/ComposedLibrary.swift" download>Download both Swift controllers</a> for iOS 16+ and Swift 6. Set the window’s root view controller to `ComposedCollectionController()` or `ComposedTableController()`. The browser demo uses illustrated landscapes and lets you override the column count. UIKit uses SF Symbols and chooses columns from the available width and Dynamic Type settings. Each native controller starts with its own queue.

### Place each tile

Subtract the gutters before dividing the width. For example, 560 points with two 10-point gutters gives three 180-point columns. The first heights are 250, 148 and 194. The fourth tile starts at **y = 158**. Expand the second tile by 84 points and the shortest column changes, so the fourth tile now starts at **y = 204**.

<<< @/public/ComposedLibrary.swift#waterfall

The group height is the largest bottom edge across **all** tiles. Using the last tile’s bottom can let the next section overlap a taller neighbor. Recompute from the first affected tile onward when a height changes. With only eight scenes, this example recomputes the whole group.

### Use the frames in a collection

`NSCollectionLayoutGroup.custom` takes frames in snapshot order, relative to the group. The example puts the eight scenes in one group so the column heights carry across the whole atlas. The section supplies the outside margins. A tap changes the height calculation and invalidates the layout without changing any item IDs.

<<< @/public/ComposedLibrary.swift#customGroup

### Use the frames in a table

A table stacks complete rows. For a small gallery, place the same frames inside one `tableFooterView`. Switch to **Table** and scroll past the books to see it. The footer owns the eight buttons, and the table handles vertical scrolling. Assign the footer again when its height changes.

<<< @/public/ComposedLibrary.swift#footer

The footer keeps all eight buttons alive. For an unbounded feed, use a collection layout that caches frames, returns attributes for the visible rectangle and invalidates affected columns when the width changes.

## Trace one update

In the [first lesson](/ios/collection-table-views), each book appeared once. Now **Walden** can appear twice. Tap it in the list and follow book `41`. Scroll the shelf sideways to see all four covers.

| What changes? | Collection | Table |
| --- | --- | --- |
| Insert a card at the front | Add `card(41)` to section 0 | Add `41` to the header collection |
| Show the checkmark | Reconfigure `row(41)` in section 2 | Reconfigure `41` in the table |
| Tap Walden again | Delete the card and keep the row | Update both data sources again |

A **snapshot** describes the ordered sections and items a data source should display. UIKit compares it with the previous snapshot to animate insertions, deletions and moves. An existing row keeps its ID when its checkmark changes, so you explicitly ask UIKit to reconfigure it.

## Compose the scroll directions

Start with a collection view if you’re building this screen from scratch. A **section provider** asks for a layout at each section index. In section 0, a group holds one card and repeats horizontally. Section 1 positions the atlas, and section 2 uses UIKit’s list layout for rows and separators.

The main collection scrolls vertically. The shelf scrolls **orthogonally**, which means across that main axis. With `.continuousGroupLeadingBoundary`, the shelf glides freely and settles at the leading edge of a group. The standalone shelf in the table header instead uses a horizontal main axis.

<<< @/public/ComposedLibrary.swift#layout

Keep the order of `Zone.allCases` and the snapshot sections in sync. Empty the queue and the collection still has three sections. Section 0 contains zero cards, so the atlas and list retain their section numbers. If your product reorders sections, resolve the section identifier from the current data source before choosing the layout.

## Give each appearance an ID

A diffable data source requires unique item identifiers across **all** sections in a snapshot. Using `41` twice in the collection would violate that rule. Include the role in the identifier so Walden can be both a card and a row.

<<< @/public/ComposedLibrary.swift#identifiers

Keep mutable state out of the identifier. The queue stores the reading order, and its membership determines the checkmarks. The book’s title can change independently of its identity.

::: details See the book IDs and queue model
<<< @/public/ComposedLibrary.swift#model
:::

## Update one collection

Create both registrations once in `viewDidLoad()`. The atlas uses a separate cell with a button. The cell provider receives a typed placement. When a cell changes roles, assign its content, background, accessories and accessibility identifier again. Otherwise a reused card could inherit a row’s checkmark.

<<< @/public/ComposedLibrary.swift#registration

Resolve the tap with `itemIdentifier(for:)` while the index path is current. Update the queue, build the next snapshot, then reconfigure only the row whose membership changed. All four rows always exist, so the changed row is present in both snapshots.

<<< @/public/ComposedLibrary.swift#combined

## Embed a shelf in a table

Keep a table view when an existing screen already depends on its editing, row actions or other table-specific behavior. A table lays out vertical rows. Give its `tableHeaderView` a separate `UICollectionView` for horizontal scrolling.

**Size the header.** A table uses the header’s frame height. The example derives that height from the current text style, removes the header when the queue is empty and reinstalls it when a book returns. The guard prevents repeated assignments during layout.

<<< @/public/ComposedLibrary.swift#header

**Apply two snapshots.** The header collection and table each own a diffable data source. They can both use the same book ID. Build both snapshots from the same queue state and retain both sources on the controller. Each view animates its own update, so their completion times can differ.

<<< @/public/ComposedLibrary.swift#separate

## Debug a disappearing row

Try removing every checked book, switching to **Table**, then adding **Dune**. Predict the two snapshots before you tap.

::: details Check the result
The header collection contains `[40]`. The table still contains `[40, 41, 42, 43]` with only Dune checked. If Dune disappears from the list, check whether you built the table from the queue instead of the catalog.

Now imagine adding a filter that hides queued books. Dune would leave the list, so remove its row from the new snapshot and skip reconfiguration for that ID. Only reconfigure identifiers that survive the update.
:::
