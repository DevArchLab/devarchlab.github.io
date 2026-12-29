<script setup>
import ReadingList from '../.vitepress/theme/ReadingList.vue'
</script>

<p class="chapter">iOS · UIKit · 01 · <a href="/ios/swiftui/grids-and-lists.html">SwiftUI</a> · <a href="/android/grids-and-lists.html">Android</a> · <a href="/web/collection-table-views.html">H5</a> · <a href="/web/vue/collection-table-views.html">Vue 3</a></p>

# Collection and table views

Browse covers in a compact grid or scan titles in a list. Tap a book, switch layouts and watch its index path.

<ReadingList />

## Follow one book

Pick **The Odyssey** in the two-column grid. It’s the third book, so UIKit calls it `item 2`. Switch to **Table** and it becomes `row 2`. Both views count from zero and have just one section, numbered `0`.

Now **reverse the order**. The Odyssey moves to position `1`, but its ID stays `42`. Use an index path to find a book **right now**. Keep the book’s ID if you need to find it after sorting or filtering.

## Start with the data

Paste the Swift blocks into one file in a UIKit app targeting iOS 16 or later. The examples use text cells so you can try them without cover images. Set your window’s root view controller to `BookGrid()` or `BookTable()` before showing the window.

```swift
import UIKit

struct Book {
    let id: Int
    let title: String
    let author: String
}

let books = [
    Book(id: 40, title: "Dune", author: "Frank Herbert"),
    Book(id: 41, title: "Walden", author: "Henry David Thoreau"),
    Book(id: 42, title: "The Odyssey", author: "Homer"),
    Book(id: 43, title: "Jane Eyre", author: "Charlotte Brontë")
]
```

Both controllers act as their view’s **data source** and **delegate**. Follow three calls in each example.

1. **Count** — Return the number of books in the section.
2. **Configure** — Dequeue a reusable cell, look up the book and set its title and author.
3. **Select** — When the reader taps a cell, the delegate receives an index path. Look up the book again and print its ID.

## UICollectionView

A collection view separates **what to show** from **where to put it**. This layout repeats a horizontal group down the screen. At 360 points wide you get two columns. At 640 you get four. Very narrow windows and accessibility text sizes get one.

```swift
final class BookGrid: UICollectionViewController {
    init() {
        let layout = UICollectionViewCompositionalLayout { _, environment in
            let width = environment.container.effectiveContentSize.width
            let size = environment.traitCollection.preferredContentSizeCategory
            let columns: Int
            if size.isAccessibilityCategory || width < 320 {
                columns = 1
            } else {
                columns = width < 640 ? 2 : 4
            }

            let fullWidth = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1),
                heightDimension: .estimated(80)
            )
            let group = NSCollectionLayoutGroup.horizontal(
                layoutSize: fullWidth,
                repeatingSubitem: NSCollectionLayoutItem(layoutSize: fullWidth),
                count: columns
            )
            group.interItemSpacing = .fixed(8)
            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = 8
            section.contentInsets = .init(top: 8, leading: 8, bottom: 8, trailing: 8)
            return section
        }
        super.init(collectionViewLayout: layout)
    }

    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.accessibilityIdentifier = "library.grid"
        collectionView.backgroundColor = .systemGroupedBackground
        collectionView.register(UICollectionViewListCell.self,
                                forCellWithReuseIdentifier: "Book")
    }

    override func collectionView(_ view: UICollectionView,
                                 numberOfItemsInSection section: Int) -> Int {
        books.count
    }

    override func collectionView(_ view: UICollectionView,
                                 cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = view.dequeueReusableCell(withReuseIdentifier: "Book", for: indexPath)
        let book = books[indexPath.item]
        var content = UIListContentConfiguration.subtitleCell()
        content.text = book.title
        content.textProperties.numberOfLines = 0
        content.secondaryText = book.author
        cell.contentConfiguration = content
        cell.backgroundConfiguration = .listGroupedCell()
        cell.accessibilityIdentifier = "library.grid.book.\(book.id)"
        return cell
    }

    override func collectionView(_ view: UICollectionView,
                                 didSelectItemAt indexPath: IndexPath) {
        print(books[indexPath.item].id)
    }
}
```

The width thresholds are choices for this shelf. Using the container width lets the layout adapt when a window resizes. At 360 points, subtract 16 for the outer insets and 8 for the gap. That leaves 336 points, or **168 points per cell**. The estimated height gives UIKit a starting point while it measures the text.

## UITableView

For one vertical column, a table view already knows how to stack rows. Keep the same data and replace `item` with `row`. Automatic row height lets a long title wrap.

```swift
final class BookTable: UITableViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.accessibilityIdentifier = "library.table"
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 60
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Book")
    }

    override func tableView(_ view: UITableView,
                            numberOfRowsInSection section: Int) -> Int {
        books.count
    }

    override func tableView(_ view: UITableView,
                            cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = view.dequeueReusableCell(withIdentifier: "Book", for: indexPath)
        let book = books[indexPath.row]
        var content = UIListContentConfiguration.subtitleCell()
        content.text = book.title
        content.textProperties.numberOfLines = 0
        content.secondaryText = book.author
        cell.contentConfiguration = content
        cell.accessibilityIdentifier = "library.table.book.\(book.id)"
        return cell
    }

    override func tableView(_ view: UITableView,
                            didSelectRowAt indexPath: IndexPath) {
        print(books[indexPath.row].id)
    }
}
```

## Try it yourself

Change the table’s data to `Array(books.reversed())`. Use that array in the count, cell and selection methods. Tap the second row. Which ID should appear in the Xcode console?

::: details Check your answer
You should see `42`. If you see `41` under a row showing The Odyssey, your selection handler is still reading the original order.

Try scrolling with a longer list. UIKit can hand you a cell that previously displayed another book. Assign every changing value each time you configure the cell, including the author and any checkmark. The reuse identifier `"Book"` describes a kind of cell. The book ID identifies the record.
:::
