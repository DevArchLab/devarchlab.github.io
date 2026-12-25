import SwiftUI

// #region books
private struct ShelfBook: Identifiable {
    let id: Int
    let title: String
    let author: String

    static let catalog = [
        ShelfBook(id: 40, title: "Dune", author: "Frank Herbert"),
        ShelfBook(id: 41, title: "Walden", author: "Henry David Thoreau"),
        ShelfBook(id: 42, title: "The Odyssey", author: "Homer"),
        ShelfBook(id: 43, title: "Jane Eyre", author: "Charlotte Brontë")
    ]

    static let startingQueue = [42, 40, 43].compactMap { id in
        catalog.first { $0.id == id }
    }
}
// #endregion books

// #region card
private struct BookButton: View {
    let book: ShelfBook
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading) {
                    Text(book.title).font(.headline)
                    Text(book.author).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityIdentifier("library.book.\(book.id)")
    }
}
// #endregion card

// #region reading
struct ReadingListDemo: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var grid = true
    @State private var reversed = false
    @State private var selectedID = 42

    var body: some View {
        let catalog = ShelfBook.catalog
        let books = reversed ? Array(catalog.reversed()) : catalog
        let column = GridItem(.flexible(), spacing: 10, alignment: .top)
        let columns = Array(repeating: column, count: typeSize.isAccessibilitySize ? 1 : 2)

        VStack(spacing: 12) {
            Picker("Layout", selection: $grid) {
                Text("Grid").tag(true)
                Text("List").tag(false)
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("library.layout")

            Button {
                reversed.toggle()
            } label: {
                Text("Reverse order").frame(minHeight: 44).contentShape(Rectangle())
            }
            .accessibilityIdentifier("library.reverse")

            if let index = books.firstIndex(where: { $0.id == selectedID }) {
                Text("Index \(index) · Book ID \(selectedID)")
                    .accessibilityIdentifier("library.selection")
            }

            if grid {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(books) { book in
                            BookButton(book: book, selected: selectedID == book.id) {
                                selectedID = book.id
                            }
                        }
                    }
                }
                .accessibilityIdentifier("library.grid")
            } else {
                List(books) { book in
                    BookButton(book: book, selected: selectedID == book.id) {
                        selectedID = book.id
                    }
                }
                .listStyle(.plain)
                .accessibilityIdentifier("library.list")
            }
        }
        .padding()
    }
}
// #endregion reading

private struct Place: Identifiable {
    let id: Int
    let name: String
    let heightRatio: CGFloat
    let color: Color

    static let atlas = [
        Place(id: 0, name: "Arrakis", heightRatio: 1.39, color: .orange),
        Place(id: 1, name: "Walden Pond", heightRatio: 0.82, color: .teal),
        Place(id: 2, name: "Ithaca", heightRatio: 1.08, color: .blue),
        Place(id: 3, name: "Thornfield", heightRatio: 1.26, color: .pink),
        Place(id: 4, name: "Concord", heightRatio: 0.76, color: .green),
        Place(id: 5, name: "Caladan", heightRatio: 1.12, color: .indigo),
        Place(id: 6, name: "The Moors", heightRatio: 0.94, color: .red),
        Place(id: 7, name: "Aegean Sea", heightRatio: 1.32, color: .cyan)
    ]
}

// #region waterfall
private struct WaterfallLayout: Layout {
    let columns: Int
    let gap: CGFloat = 10

    private func frames(width: CGFloat, subviews: Subviews) -> [CGRect] {
        let count = max(1, columns)
        let itemWidth = max(0, (width - gap * CGFloat(count - 1)) / CGFloat(count))
        let proposal = ProposedViewSize(width: itemWidth, height: nil)
        var bottoms = Array(repeating: CGFloat.zero, count: count)

        return subviews.map { child in
            let lane = bottoms.indices.min { bottoms[$0] < bottoms[$1] } ?? 0
            let height = child.sizeThatFits(proposal).height
            let rect = CGRect(x: CGFloat(lane) * (itemWidth + gap), y: bottoms[lane],
                              width: itemWidth, height: height)
            bottoms[lane] = rect.maxY + gap
            return rect
        }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews,
                      cache: inout ()) -> CGSize {
        let proposed = proposal.width ?? .infinity
        let width = proposed.isFinite ? proposed : CGFloat(columns) * 160
        let tiles = frames(width: width, subviews: subviews)
        return CGSize(width: width, height: tiles.map(\.maxY).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize,
                       subviews: Subviews, cache: inout ()) {
        let tiles = frames(width: bounds.width, subviews: subviews)
        for (child, tile) in zip(subviews, tiles) {
            child.place(at: CGPoint(x: bounds.minX + tile.minX, y: bounds.minY + tile.minY),
                        anchor: .topLeading,
                        proposal: ProposedViewSize(width: tile.width, height: nil))
        }
    }
}
// #endregion waterfall

// #region tiles
private struct SceneTiles: View {
    @Binding var expandedID: Int?

    var body: some View {
        ForEach(Place.atlas) { place in
            let expanded = expandedID == place.id
            Button {
                expandedID = expanded ? nil : place.id
            } label: {
                ZStack(alignment: .bottomLeading) {
                    Color.clear
                        .aspectRatio(1 / place.heightRatio, contentMode: .fit)
                        .padding(.bottom, expanded ? 84 : 0)
                    VStack(alignment: .leading, spacing: 6) {
                        Image(systemName: expanded ? "minus.circle" : "plus.circle")
                            .accessibilityHidden(true)
                        Text(place.name).font(.headline)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(10)
                }
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(place.color.opacity(0.24), in: RoundedRectangle(cornerRadius: 12))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(expanded ? Text("Expanded") : Text("Collapsed"))
            .accessibilityIdentifier("atlas.scene.\(place.id)")
        }
    }
}
// #endregion tiles

// #region shelf
private struct NextShelf: View {
    let queue: [ShelfBook]

    var body: some View {
        Text("Up next · \(queue.count)").font(.headline)
        if queue.isEmpty {
            Text("Select a book below to start a queue.")
        } else {
            ScrollView(.horizontal) {
                LazyHStack(spacing: 10) {
                    ForEach(queue) { book in
                        Text(book.title)
                            .font(.headline)
                            .padding()
                            .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
                            .accessibilityIdentifier("atlas.shelf.\(book.id)")
                    }
                }
            }
            .accessibilityIdentifier("atlas.shelf")
        }
    }
}
// #endregion shelf

// #region mixed
struct MixedLibraryDemo: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var waterfall = true
    @State private var columnCount = 2
    @State private var expandedID: Int?
    @State private var queue = ShelfBook.startingQueue

    var body: some View {
        let count = typeSize.isAccessibilitySize ? 1 : columnCount
        let column = GridItem(.flexible(), spacing: 10, alignment: .top)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                Picker("Layout", selection: $waterfall) {
                    Text("Waterfall").tag(true)
                    Text("Aligned").tag(false)
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("atlas.layout")

                NextShelf(queue: queue)
                Text("Story atlas").font(.headline)
                if !typeSize.isAccessibilitySize {
                    Picker("Columns", selection: $columnCount) {
                        Text("2 columns").tag(2)
                        Text("3 columns").tag(3)
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("atlas.columns")
                }

                if waterfall {
                    WaterfallLayout(columns: count) {
                        SceneTiles(expandedID: $expandedID)
                    }
                } else {
                    LazyVGrid(columns: Array(repeating: column, count: count), spacing: 10) {
                        SceneTiles(expandedID: $expandedID)
                    }
                }

                Text("All books").font(.headline)
                ForEach(ShelfBook.catalog) { book in
                    BookButton(book: book, selected: queue.contains { $0.id == book.id }) {
                        if let index = queue.firstIndex(where: { $0.id == book.id }) {
                            queue.remove(at: index)
                        } else {
                            queue.insert(book, at: 0)
                        }
                    }
                }
            }
            .padding()
        }
        .accessibilityIdentifier("atlas.library")
    }
}
// #endregion mixed
