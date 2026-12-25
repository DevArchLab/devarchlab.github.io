import UIKit

// #region model
enum LibraryBook: Int, CaseIterable, Sendable {
    case dune = 40, walden = 41, odyssey = 42, janeEyre = 43

    var title: String {
        switch self {
        case .dune: "Dune"
        case .walden: "Walden"
        case .odyssey: "The Odyssey"
        case .janeEyre: "Jane Eyre"
        }
    }
}

@MainActor
final class ReadingQueue {
    private(set) var books: [LibraryBook] = [.odyssey, .dune, .janeEyre]

    func toggle(_ book: LibraryBook) {
        if let index = books.firstIndex(of: book) {
            books.remove(at: index)
        } else {
            books.insert(book, at: 0)
        }
    }
}
// #endregion model

// #region waterfall
struct WaterfallPlan {
    let frames: [CGRect]
    let height: CGFloat

    init(width: CGFloat, columns: Int, ratios: [CGFloat],
         minimum: CGFloat, expanded: Int?, gap: CGFloat = 10) {
        precondition(columns > 0 && ratios.allSatisfy { $0 > 0 })
        let w = max(1, (width - CGFloat(columns - 1) * gap) / CGFloat(columns))
        // Scale short cards up together so their heights still differ on narrow screens.
        let scale = max(w, minimum / (ratios.min() ?? 1))
        var bottoms = Array(repeating: CGFloat.zero, count: columns)
        var result = [CGRect]()
        for (index, ratio) in ratios.enumerated() {
            let column = bottoms.indices.min { bottoms[$0] < bottoms[$1] }!
            let height = (scale * ratio).rounded() + (expanded == index ? 84 : 0)
            let frame = CGRect(x: CGFloat(column) * (w + gap), y: bottoms[column],
                               width: w, height: height)
            result.append(frame)
            bottoms[column] = frame.maxY + gap
        }
        frames = result
        height = result.map(\.maxY).max() ?? 0
    }
}
// #endregion waterfall

struct StoryScene: Sendable, Hashable {
    let id: Int
    let name: String
    let ratio: CGFloat
    let symbol: String
    let color: UIColor

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    static let places: [StoryScene] = [
        .init(id: 0, name: "Arrakis", ratio: 1.39, symbol: "sun.max.fill", color: .systemOrange),
        .init(id: 1, name: "Walden Pond", ratio: 0.82, symbol: "water.waves", color: .systemTeal),
        .init(id: 2, name: "Ithaca", ratio: 1.08, symbol: "sailboat.fill", color: .systemBlue),
        .init(id: 3, name: "Thornfield", ratio: 1.26, symbol: "house.fill", color: .systemPink),
        .init(id: 4, name: "Concord", ratio: 0.76, symbol: "leaf.fill", color: .systemGreen),
        .init(id: 5, name: "Caladan", ratio: 1.12, symbol: "moon.stars.fill", color: .systemIndigo),
        .init(id: 6, name: "The Moors", ratio: 0.94, symbol: "wind", color: .systemRed),
        .init(id: 7, name: "Aegean Sea", ratio: 1.32, symbol: "ferry.fill", color: .systemCyan)
    ]
}

@MainActor
final class StoryAtlas {
    private var expanded: StoryScene?

    func toggle(_ scene: StoryScene) {
        expanded = expanded == scene ? nil : scene
    }

    func plan(width: CGFloat, traits: UITraitCollection) -> WaterfallPlan {
        let largeText = traits.preferredContentSizeCategory.isAccessibilityCategory
        let columns = largeText || width < 220 ? 1 : (width < 480 ? 2 : 3)
        let font = UIFont.preferredFont(forTextStyle: .body, compatibleWith: traits)
        let minimum = max(102, ceil(font.lineHeight * 3) + 36)
        return WaterfallPlan(width: width, columns: columns, ratios: StoryScene.places.map(\.ratio),
                             minimum: minimum, expanded: expanded.flatMap { StoryScene.places.firstIndex(of: $0) })
    }

    // #region customGroup
    func section(_ env: NSCollectionLayoutEnvironment) -> NSCollectionLayoutSection {
        let width = env.container.effectiveContentSize.width - 32
        let layout = plan(width: width, traits: env.traitCollection)
        let size = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1),
                                          heightDimension: .absolute(layout.height))
        let group = NSCollectionLayoutGroup.custom(layoutSize: size) { _ in
            layout.frames.map { NSCollectionLayoutGroupCustomItem(frame: $0) }
        }
        let section = NSCollectionLayoutSection(group: group)
        section.contentInsets = .init(top: 16, leading: 16, bottom: 16, trailing: 16)
        return section
    }
    // #endregion customGroup
}

@MainActor
private func configureScene(_ button: UIButton, scene: StoryScene, toggle: @escaping () -> Void) {
    var style = UIButton.Configuration.tinted()
    style.title = scene.name
    style.titleLineBreakMode = .byWordWrapping
    style.baseForegroundColor = .label
    style.baseBackgroundColor = scene.color
    style.image = UIImage(systemName: scene.symbol)
    style.imagePlacement = .top
    style.imagePadding = 6
    button.configuration = style
    button.accessibilityIdentifier = "library.scene.\(scene.id)"
    // A named action replaces the previous binding when a cell is reused.
    let action = UIAction(identifier: UIAction.Identifier("toggleScene")) { _ in toggle() }
    button.addAction(action, for: .primaryActionTriggered)
}

private final class SceneCell: UICollectionViewCell {
    let button = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        button.frame = contentView.bounds
        button.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        contentView.addSubview(button)
    }

    required init?(coder: NSCoder) { nil }
}

// #region layout
enum Zone: Int, CaseIterable, Sendable { case shelf, atlas, list }

@MainActor
enum LibraryLayout {
    static func cardHeight(_ traits: UITraitCollection) -> CGFloat {
        let font = UIFont.preferredFont(forTextStyle: .body, compatibleWith: traits)
        return ceil(font.lineHeight) + 40
    }

    static func cards(_ env: NSCollectionLayoutEnvironment) -> NSCollectionLayoutSection {
        let size = NSCollectionLayoutSize(
            widthDimension: .estimated(150),
            heightDimension: .absolute(cardHeight(env.traitCollection))
        )
        let item = NSCollectionLayoutItem(layoutSize: size)
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: size, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 10
        section.contentInsets = .init(top: 0, leading: 16, bottom: 0, trailing: 16)
        return section
    }

    static func mixed(atlas: StoryAtlas) -> UICollectionViewLayout {
        UICollectionViewCompositionalLayout { index, env in
            if Zone(rawValue: index) == .shelf {
                let section = cards(env)
                section.orthogonalScrollingBehavior = .continuousGroupLeadingBoundary
                return section
            }
            if Zone(rawValue: index) == .atlas { return atlas.section(env) }
            let list = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
            return .list(using: list, layoutEnvironment: env)
        }
    }

    static func horizontal() -> UICollectionViewLayout {
        let config = UICollectionViewCompositionalLayoutConfiguration()
        config.scrollDirection = .horizontal
        return UICollectionViewCompositionalLayout(
            sectionProvider: { _, env in cards(env) }, configuration: config
        )
    }
}
// #endregion layout

@MainActor
private func configureCard(_ cell: UICollectionViewListCell, book: LibraryBook) {
    var content = UIListContentConfiguration.cell()
    content.text = book.title
    content.textProperties.numberOfLines = 1
    cell.contentConfiguration = content
    var background = UIBackgroundConfiguration.listGroupedCell()
    background.backgroundColor = .secondarySystemGroupedBackground
    background.cornerRadius = 12
    cell.backgroundConfiguration = background
    cell.accessibilityIdentifier = "library.shelf.\(book.rawValue)"
}

// #region identifiers
enum Placement: Hashable, Sendable {
    case card(LibraryBook)
    case scene(StoryScene)
    case row(LibraryBook)
}
// #endregion identifiers

final class ComposedCollectionController: UICollectionViewController {
    private let queue = ReadingQueue()
    private var source: UICollectionViewDiffableDataSource<Zone, Placement>!

    private let atlas = StoryAtlas()

    init() { super.init(collectionViewLayout: LibraryLayout.mixed(atlas: atlas)) }
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.accessibilityIdentifier = "library.collection"
        collectionView.backgroundColor = .systemGroupedBackground

        // #region registration
        let scenes = UICollectionView.CellRegistration<SceneCell, StoryScene> { [weak self] cell, _, scene in
            configureScene(cell.button, scene: scene) { [weak self] in
                self?.atlas.toggle(scene)
                self?.collectionView.collectionViewLayout.invalidateLayout()
            }
        }
        let registration = UICollectionView.CellRegistration<UICollectionViewListCell, Placement> {
            [queue] cell, _, item in
            switch item {
            case .scene:
                preconditionFailure("Scenes use the dedicated registration")
            case .card(let book):
                configureCard(cell, book: book)
                cell.accessories = []
            case .row(let book):
                var content = UIListContentConfiguration.cell()
                content.text = book.title
                content.textProperties.numberOfLines = 0
                cell.contentConfiguration = content
                cell.backgroundConfiguration = .listGroupedCell()
                cell.accessories = queue.books.contains(book) ? [.checkmark()] : []
                cell.accessibilityIdentifier = "library.collection.row.\(book.rawValue)"
            }
        }
        source = UICollectionViewDiffableDataSource(collectionView: collectionView) {
            view, path, item in
            if case .scene(let scene) = item {
                return view.dequeueConfiguredReusableCell(using: scenes, for: path, item: scene)
            }
            return view.dequeueConfiguredReusableCell(using: registration, for: path, item: item)
        }
        // #endregion registration
        render()
    }

    // #region combined
    private func render(changed: LibraryBook? = nil) {
        var next = NSDiffableDataSourceSnapshot<Zone, Placement>()
        next.appendSections(Zone.allCases)
        next.appendItems(queue.books.map(Placement.card), toSection: .shelf)
        next.appendItems(StoryScene.places.map(Placement.scene), toSection: .atlas)
        next.appendItems(LibraryBook.allCases.map(Placement.row), toSection: .list)
        if let changed { next.reconfigureItems([.row(changed)]) }
        source.apply(next, animatingDifferences: changed != nil)
    }

    override func collectionView(_ view: UICollectionView,
                                 shouldSelectItemAt path: IndexPath) -> Bool {
        if case .row = source.itemIdentifier(for: path) { return true }
        return false
    }

    override func collectionView(_ view: UICollectionView,
                                 didSelectItemAt path: IndexPath) {
        view.deselectItem(at: path, animated: true)
        guard case .row(let book) = source.itemIdentifier(for: path) else { return }
        queue.toggle(book)
        render(changed: book)
    }
    // #endregion combined
}

final class ComposedTableController: UITableViewController {
    private let queue = ReadingQueue()
    private let atlas = StoryAtlas()
    private let footer = UIView()
    private var tiles: [UIButton] = []
    private let shelf = UICollectionView(frame: .zero, collectionViewLayout: LibraryLayout.horizontal())
    private var cards: UICollectionViewDiffableDataSource<Zone, LibraryBook>!
    private var rows: UITableViewDiffableDataSource<Zone, LibraryBook>!

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.accessibilityIdentifier = "library.table"
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 56
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Book")
        shelf.accessibilityIdentifier = "library.header"
        shelf.allowsSelection = false
        tiles = StoryScene.places.map { scene in
            let tile = UIButton(type: .system)
            configureScene(tile, scene: scene) { [weak self] in
                self?.atlas.toggle(scene)
                self?.sizeFooter()
            }
            footer.addSubview(tile)
            return tile
        }
        shelf.backgroundColor = .systemGroupedBackground

        let registration = UICollectionView.CellRegistration<UICollectionViewListCell, LibraryBook> {
            cell, _, book in configureCard(cell, book: book)
        }
        cards = UICollectionViewDiffableDataSource(collectionView: shelf) { view, path, book in
            view.dequeueConfiguredReusableCell(using: registration, for: path, item: book)
        }
        rows = UITableViewDiffableDataSource(tableView: tableView) { [queue] view, path, book in
            let cell = view.dequeueReusableCell(withIdentifier: "Book", for: path)
            var content = cell.defaultContentConfiguration()
            content.text = book.title
            content.textProperties.numberOfLines = 0
            cell.contentConfiguration = content
            cell.accessoryType = queue.books.contains(book) ? .checkmark : .none
            cell.accessibilityIdentifier = "library.table.row.\(book.rawValue)"
            return cell
        }
        render()
    }

    // #region header
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        sizeHeader()
        sizeFooter()
    }

    private func sizeHeader() {
        if queue.books.isEmpty {
            if tableView.tableHeaderView != nil { tableView.tableHeaderView = nil }
            return
        }
        let height = LibraryLayout.cardHeight(tableView.traitCollection)
        guard tableView.tableHeaderView !== shelf || shelf.frame.height != height else { return }
        shelf.frame.size = CGSize(width: tableView.bounds.width, height: height)
        shelf.collectionViewLayout.invalidateLayout()
        tableView.tableHeaderView = shelf
    }
    // #endregion header

    // #region footer
    private func sizeFooter() {
        let width = tableView.bounds.width
        let inset = tableView.safeAreaInsets
        let available = width - inset.left - inset.right - 32
        guard available > 0 else { return }
        let plan = atlas.plan(width: available, traits: tableView.traitCollection)
        for (tile, frame) in zip(tiles, plan.frames) {
            tile.frame = frame.offsetBy(dx: inset.left + 16, dy: 16)
        }
        let size = CGSize(width: width, height: plan.height + 32)
        guard tableView.tableFooterView !== footer || footer.frame.size != size else { return }
        footer.frame.size = size
        tableView.tableFooterView = footer
    }
    // #endregion footer

    // #region separate
    private func render(changed: LibraryBook? = nil) {
        var header = NSDiffableDataSourceSnapshot<Zone, LibraryBook>()
        header.appendSections([.shelf])
        header.appendItems(queue.books)
        sizeHeader()
        cards.apply(header, animatingDifferences: changed != nil)

        var body = NSDiffableDataSourceSnapshot<Zone, LibraryBook>()
        body.appendSections([.list])
        body.appendItems(LibraryBook.allCases)
        if let changed { body.reconfigureItems([changed]) }
        rows.apply(body, animatingDifferences: changed != nil)
    }

    override func tableView(_ view: UITableView, didSelectRowAt path: IndexPath) {
        view.deselectRow(at: path, animated: true)
        guard let book = rows.itemIdentifier(for: path) else { return }
        queue.toggle(book)
        render(changed: book)
    }
    // #endregion separate
}
