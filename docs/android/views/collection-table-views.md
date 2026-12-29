<script setup>
import ReadingList from '../../.vitepress/theme/ReadingList.vue'
</script>

<TechnologyNav />

# RecyclerView grids and lists

Build a two-column collection and a table-style list with classic Android Views. XML defines one book cell. Java tells the same `RecyclerView` how to arrange those cells.

<ReadingList framework="RecyclerView" />

## Follow a book through a move

Select **The Odyssey**. Switch to **List**, then press **Reverse order**. Watch the position change while the checkmark stays with book `42`.

| Layout | Adapter position | Row | Column | Book ID |
| --- | ---: | ---: | ---: | ---: |
| Grid | 2 | 1 | 0 | 42 |
| List | 2 | 2 | 0 | 42 |
| Reversed list | 1 | 1 | 0 | 42 |

Positions start at zero. In a two-column grid, integer division by two gives the row and the remainder gives the column. If you saved position `2` as the selection, reversing the list would put the checkmark on **Walden**.

## Run the Java and XML sample

<a href="/AndroidViews.zip" download>Download the Android Views project</a> and open the extracted folder containing `settings.gradle` in Android Studio. Choose **app** and run **Books** on Android 6.0 or later. The browser illustrates the interactions with book covers. The native app uses Android widgets with text and checkmarks.

The project uses Android SDK 36 and Android Gradle Plugin 9.4.0. It has no Gradle wrapper. Configure a local Gradle 9.6.0 installation with JDK 21, or run `gradle :app:assembleDebug` from the extracted folder with those tools on your path.

## Define the container and cell

In `library.xml`, a vertical `LinearLayout` places the controls above the list. Weight `1` gives the list the remaining height so it owns the vertical scroll.

<<< @/../examples/android-views/app/src/main/res/layout/library.xml#recycler

In `book.xml`, `match_parent` fills the space the layout manager assigns. That is one column in the grid and the whole row in the list.

<<< @/../examples/android-views/app/src/main/res/layout/book.xml

## Switch layout managers

The [RecyclerView guide](https://developer.android.com/develop/ui/views/layout/recyclerview) separates placement, data and reusable views. In `LibraryActivity`, the mode button flips `state.grid` and calls `showBooks()` through `display()`. Both managers use the same `BookAdapter`. Reversing the data only calls `updateBooks()`.

<<< @/../examples/android-views/app/src/main/java/devarchlab/views/LibraryActivity.java#basic

## Keep selection by ID

`LibraryState` builds a fresh list of immutable books for each change. This leaves the previous list intact for comparison.

<<< @/../examples/android-views/app/src/main/java/devarchlab/views/LibraryState.java#selection

`BookAdapter` extends `ListAdapter<Book, BookAdapter.Holder>` and passes this callback to `super(DIFF)`. The first comparison identifies a move. The second catches a changed title, author or checkmark on the same book.

<<< @/../examples/android-views/app/src/main/java/devarchlab/views/BookAdapter.java#diff

## Bind a recycled cell

Inflate with `parent, false` to get the right layout parameters while leaving attachment to RecyclerView. On every bind, write both the text and the checked state. Otherwise a recycled view can carry another book’s checkmark.

At tap time, read [getBindingAdapterPosition()](https://developer.android.com/reference/androidx/recyclerview/widget/RecyclerView.ViewHolder#getBindingAdapterPosition()). A captured bind position can be stale after a move. Skip `NO_POSITION` when the holder no longer represents an item.

<<< @/../examples/android-views/app/src/main/java/devarchlab/views/BookAdapter.java#holder

The click callback saves the ID and calls `updateBooks()`. The read-only `pick.xml` branch and `fullWidth()` helper come into play in [compositional layouts](./compositional-layouts). Compare this with [selection in Jetpack Compose](../grids-and-lists).
