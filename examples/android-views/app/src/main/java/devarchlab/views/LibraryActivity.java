package devarchlab.views;

import android.app.Activity;
import android.os.Bundle;
import android.widget.Button;
import android.widget.RadioGroup;
import android.widget.TextView;

import androidx.core.graphics.Insets;
import androidx.core.view.ViewCompat;
import androidx.core.view.WindowInsetsCompat;
import androidx.recyclerview.widget.GridLayoutManager;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;

import java.util.List;
import devarchlab.views.LibraryState.Book;

public final class LibraryActivity extends Activity {
    private final LibraryState state = new LibraryState();
    private final BookAdapter books = new BookAdapter(id -> {
        state.selectedId = id;
        updateBooks();
    });
    private RecyclerView list;
    private Button mode, action;
    private TextView status;
    private MixedLayout mixed;
    private boolean showMixed;

    @Override protected void onCreate(Bundle saved) {
        super.onCreate(saved);
        setContentView(R.layout.library);
        ViewCompat.setOnApplyWindowInsetsListener(findViewById(R.id.root), (root, window) -> {
            Insets bars = window.getInsets(WindowInsetsCompat.Type.systemBars()
                    | WindowInsetsCompat.Type.displayCutout());
            root.setPadding(bars.left, bars.top, bars.right, bars.bottom);
            return window;
        });
        list = findViewById(R.id.library);
        status = findViewById(R.id.status);
        mode = findViewById(R.id.mode);
        action = findViewById(R.id.action);
        if (saved != null) {
            showMixed = saved.getBoolean("mixed");
            state.selectedId = saved.getInt("selected");
            state.reversed = saved.getBoolean("reversed");
            state.grid = saved.getBoolean("grid");
            state.queue.clear();
            state.queue.addAll(saved.getIntegerArrayList("queue"));
        }
        mixed = new MixedLayout(state);
        if (saved != null) {
            mixed.columns = saved.getInt("columns");
            mixed.aligned = saved.getBoolean("aligned");
            mixed.scenes.expanded = saved.getString("expanded");
        }
        RadioGroup lesson = findViewById(R.id.lesson);
        lesson.check(showMixed ? R.id.mixed : R.id.reading);
        lesson.setOnCheckedChangeListener((group, id) -> {
            showMixed = id == R.id.mixed;
            display();
        });
        mode.setOnClickListener(v -> {
            if (showMixed) mixed.aligned = !mixed.aligned;
            else state.grid = !state.grid;
            display();
        });
        action.setOnClickListener(v -> {
            if (showMixed) {
                mixed.columns = mixed.columns == 2 ? 3 : 2;
                display();
            } else {
                state.reversed = !state.reversed;
                updateBooks();
            }
        });
        display();
    }

    private void display() {
        list.setAdapter(null);
        if (showMixed) {
            mixed.install(list);
            mode.setText(mixed.aligned ? R.string.waterfall : R.string.aligned);
            action.setText(getString(R.string.columns, mixed.columns == 2 ? 3 : 2));
            status.setText(getString(mixed.aligned ? R.string.aligned : R.string.waterfall)
                    + " · " + getString(R.string.columns, mixed.columns));
        } else {
            showBooks();
        }
    }

    // #region basic
    private void showBooks() {
        list.setLayoutManager(state.grid
                ? new GridLayoutManager(this, 2)
                : new LinearLayoutManager(this));
        list.setAdapter(books);
        mode.setText(state.grid ? R.string.list : R.string.grid);
        action.setText(R.string.reverse);
        updateBooks();
    }

    private void updateBooks() {
        List<Book> rows = state.readingList();
        books.submitList(rows);
        for (int i = 0; i < rows.size(); i++) {
            Book book = rows.get(i);
            if (book.checked) status.setText(getString(R.string.selection, book.title, i, book.id));
        }
    }
    // #endregion basic

    @Override protected void onSaveInstanceState(Bundle out) {
        out.putBoolean("mixed", showMixed);
        out.putInt("selected", state.selectedId);
        out.putBoolean("reversed", state.reversed);
        out.putBoolean("grid", state.grid);
        out.putIntegerArrayList("queue", state.queue);
        out.putInt("columns", mixed.columns);
        out.putBoolean("aligned", mixed.aligned);
        out.putString("expanded", mixed.scenes.expanded);
        super.onSaveInstanceState(out);
    }
}
