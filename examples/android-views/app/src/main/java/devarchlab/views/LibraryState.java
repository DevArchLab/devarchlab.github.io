package devarchlab.views;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

final class LibraryState {
    static final class Book {
        final int id;
        final String title, author;
        final boolean checked;

        Book(int id, String title, String author, boolean checked) {
            this.id = id;
            this.title = title;
            this.author = author;
            this.checked = checked;
        }
    }

    private static final Book[] BOOKS = {
        new Book(40, "Dune", "Frank Herbert", false),
        new Book(41, "Walden", "Henry David Thoreau", false),
        new Book(42, "The Odyssey", "Homer", false),
        new Book(43, "Jane Eyre", "Charlotte Brontë", false)
    };

    // #region selection
    int selectedId = 42;
    boolean reversed;
    boolean grid = true;

    List<Book> readingList() {
        List<Book> rows = new ArrayList<>();
        for (Book book : BOOKS) {
            rows.add(new Book(book.id, book.title, book.author, book.id == selectedId));
        }
        if (reversed) Collections.reverse(rows);
        return rows;
    }
    // #endregion selection

    // #region queue
    final ArrayList<Integer> queue = new ArrayList<>(Arrays.asList(42, 40, 43));

    void toggle(int id) {
        if (!queue.remove(Integer.valueOf(id))) queue.add(0, id);
    }

    List<Book> shelf() {
        List<Book> cards = new ArrayList<>();
        for (int id : queue) {
            for (Book book : BOOKS) if (book.id == id) cards.add(book);
        }
        return cards;
    }

    List<Book> catalog() {
        List<Book> rows = new ArrayList<>();
        for (Book book : BOOKS) {
            rows.add(new Book(book.id, book.title, book.author, queue.contains(book.id)));
        }
        return rows;
    }
    // #endregion queue
}
