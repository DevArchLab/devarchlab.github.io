package devarchlab.library

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.GridItemSpan
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.staggeredgrid.LazyVerticalStaggeredGrid
import androidx.compose.foundation.lazy.staggeredgrid.StaggeredGridCells
import androidx.compose.foundation.lazy.staggeredgrid.StaggeredGridItemSpan
import androidx.compose.foundation.lazy.staggeredgrid.items
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

// #region catalog
private data class Book(val id: Int, val title: String, val author: String)

private val books = listOf(
    Book(40, "Dune", "Frank Herbert"),
    Book(41, "Walden", "Henry David Thoreau"),
    Book(42, "The Odyssey", "Homer"),
    Book(43, "Jane Eyre", "Charlotte Brontë")
)
// #endregion catalog

// #region book
@Composable
private fun BookCard(book: Book, selected: Boolean, onClick: () -> Unit) {
    Surface(
        selected = selected,
        onClick = onClick,
        modifier = Modifier.fillMaxWidth(),
        shape = MaterialTheme.shapes.medium,
        color = if (selected) MaterialTheme.colorScheme.primaryContainer
                else MaterialTheme.colorScheme.surfaceVariant
    ) {
        Column(Modifier.padding(16.dp)) {
            Text(book.title, style = MaterialTheme.typography.titleMedium)
            Text(book.author, style = MaterialTheme.typography.bodySmall)
        }
    }
}
// #endregion book

// #region basic
@Composable
fun ReadingListDemo(modifier: Modifier = Modifier) {
    var grid by rememberSaveable { mutableStateOf(true) }
    var reverse by rememberSaveable { mutableStateOf(false) }
    var selectedId by rememberSaveable { mutableIntStateOf(42) }
    val visibleBooks = if (reverse) books.reversed() else books

    Column(modifier.fillMaxSize().padding(12.dp)) {
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            FilterChip(grid, { grid = true }, { Text("Grid") })
            FilterChip(!grid, { grid = false }, { Text("List") })
            TextButton(onClick = { reverse = !reverse }) { Text("Reverse") }
        }
        val index = visibleBooks.indexOfFirst { it.id == selectedId }
        Text("Index $index  ·  Book ID $selectedId", Modifier.padding(vertical = 12.dp))

        if (grid) {
            LazyVerticalGrid(
                columns = GridCells.Fixed(2),
                horizontalArrangement = Arrangement.spacedBy(10.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                items(visibleBooks, key = { it.id }) { book ->
                    BookCard(book, selectedId == book.id) { selectedId = book.id }
                }
            }
        } else {
            LazyColumn(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                items(visibleBooks, key = { it.id }) { book ->
                    BookCard(book, selectedId == book.id) { selectedId = book.id }
                }
            }
        }
    }
}
// #endregion basic

private data class Scene(val id: Int, val name: String, val ratio: Float, val color: Color)

private val scenes = listOf(
    Scene(0, "Arrakis", 1.39f, Color(0xFF923B25)),
    Scene(1, "Walden Pond", .82f, Color(0xFF16675C)),
    Scene(2, "Ithaca", 1.08f, Color(0xFF235694)),
    Scene(3, "Thornfield", 1.26f, Color(0xFF763655)),
    Scene(4, "Concord", .76f, Color(0xFF455C3C)),
    Scene(5, "Caladan", 1.12f, Color(0xFF50457A)),
    Scene(6, "The Moors", .94f, Color(0xFF863E40)),
    Scene(7, "Aegean Sea", 1.32f, Color(0xFF16616A))
)

// #region shelf
@Composable
private fun Shelf(queue: List<Int>) {
    Column {
        Text("Up next · ${queue.size}", style = MaterialTheme.typography.titleMedium)
        if (queue.isEmpty()) Text("Select a book below to start a queue.")
        LazyRow(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            items(queue, key = { it }) { id ->
                val book = books.first { it.id == id }
                Card(Modifier.width(180.dp)) {
                    Column(Modifier.padding(12.dp)) {
                        Text(book.title)
                        Text(book.author, style = MaterialTheme.typography.bodySmall)
                    }
                }
            }
        }
    }
}
// #endregion shelf

// #region tile
@Composable
private fun SceneTile(scene: Scene, width: Dp, expanded: Boolean, onClick: () -> Unit) {
    val height = maxOf(120.dp, width) * scene.ratio + if (expanded) 84.dp else 0.dp
    Surface(
        selected = expanded,
        onClick = onClick,
        modifier = Modifier.fillMaxWidth().heightIn(min = height),
        shape = MaterialTheme.shapes.medium,
        color = scene.color,
        contentColor = Color.White
    ) {
        Box(Modifier.padding(10.dp), contentAlignment = Alignment.BottomStart) {
            Text(scene.name + if (expanded) " −" else " +")
        }
    }
}
// #endregion tile

@Composable
fun MixedLibraryDemo(modifier: Modifier = Modifier) {
    // #region state
    var waterfall by rememberSaveable { mutableStateOf(true) }
    var columns by rememberSaveable { mutableIntStateOf(2) }
    var expanded by rememberSaveable { mutableStateOf<Int?>(null) }
    var queue by rememberSaveable { mutableStateOf(arrayListOf(42, 40, 43)) }

    fun toggle(id: Int) {
        queue = ArrayList(queue).apply {
            if (!remove(id)) add(0, id)
        }
    }
    // #endregion state

    Column(modifier.fillMaxSize().padding(12.dp)) {
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            FilterChip(waterfall, { waterfall = true }, { Text("Waterfall") })
            FilterChip(!waterfall, { waterfall = false }, { Text("Aligned") })
        }
        TextButton(onClick = { columns = if (columns == 2) 3 else 2 }) {
            Text("$columns columns · Change")
        }
        BoxWithConstraints(Modifier.fillMaxWidth().weight(1f)) {
            val gap = 10.dp
            val width = (maxWidth - gap * (columns - 1)) / columns
            val tile: @Composable (Scene) -> Unit = { scene ->
                SceneTile(scene, width, expanded == scene.id) {
                    expanded = if (expanded == scene.id) null else scene.id
                }
            }
            val row: @Composable (Book) -> Unit = { book ->
                BookCard(book, book.id in queue) { toggle(book.id) }
            }

            if (waterfall) {
                // #region staggered
                LazyVerticalStaggeredGrid(
                    columns = StaggeredGridCells.Fixed(columns),
                    horizontalArrangement = Arrangement.spacedBy(gap),
                    verticalItemSpacing = gap
                ) {
                    val full = StaggeredGridItemSpan.FullLine
                    item(key = "shelf", span = full) { Shelf(queue) }
                    items(scenes, key = { "scene:${it.id}" }) { tile(it) }
                    item(key = "heading", span = full) { Text("All books") }
                    items(books, key = { "book:${it.id}" }, span = { full }) { row(it) }
                }
                // #endregion staggered
            } else {
                // #region aligned
                LazyVerticalGrid(
                    columns = GridCells.Fixed(columns),
                    horizontalArrangement = Arrangement.spacedBy(gap),
                    verticalArrangement = Arrangement.spacedBy(gap)
                ) {
                    item(key = "shelf", span = { GridItemSpan(maxLineSpan) }) { Shelf(queue) }
                    items(scenes, key = { "scene:${it.id}" }) { tile(it) }
                    item(key = "heading", span = { GridItemSpan(maxLineSpan) }) { Text("All books") }
                    items(books, key = { "book:${it.id}" },
                        span = { GridItemSpan(maxLineSpan) }) { row(it) }
                }
                // #endregion aligned
            }
        }
    }
}
