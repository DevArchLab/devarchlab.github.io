package devarchlab.views;

import android.view.LayoutInflater;
import android.view.ViewGroup;
import android.widget.CheckedTextView;
import android.widget.TextView;

import androidx.recyclerview.widget.DiffUtil;
import androidx.recyclerview.widget.ListAdapter;
import androidx.recyclerview.widget.RecyclerView;

import devarchlab.views.LibraryState.Book;

final class BookAdapter extends ListAdapter<Book, BookAdapter.Holder> {
    interface OnBookClick { void select(int id); }
    private final OnBookClick listener;

    // #region diff
    private static final DiffUtil.ItemCallback<Book> DIFF = new DiffUtil.ItemCallback<Book>() {
        @Override public boolean areItemsTheSame(Book oldBook, Book newBook) {
            return oldBook.id == newBook.id;
        }

        @Override public boolean areContentsTheSame(Book oldBook, Book newBook) {
            return oldBook.checked == newBook.checked
                    && oldBook.title.equals(newBook.title)
                    && oldBook.author.equals(newBook.author);
        }
    };
    // #endregion diff

    BookAdapter(OnBookClick listener) {
        super(DIFF);
        this.listener = listener;
    }

    // #region holder
    static final class Holder extends RecyclerView.ViewHolder {
        final TextView label;

        Holder(TextView label) {
            super(label);
            this.label = label;
        }
    }

    @Override public Holder onCreateViewHolder(ViewGroup parent, int type) {
        int layout = listener == null ? R.layout.pick : R.layout.book;
        TextView view = (TextView) LayoutInflater.from(parent.getContext())
                .inflate(layout, parent, false);
        Holder holder = new Holder(view);
        if (listener != null) {
            view.setOnClickListener(v -> {
                int position = holder.getBindingAdapterPosition();
                if (position != RecyclerView.NO_POSITION) listener.select(getItem(position).id);
            });
        }
        return holder;
    }

    @Override public void onBindViewHolder(Holder holder, int position) {
        Book book = getItem(position);
        TextView view = holder.label;
        view.setText(view.getResources().getString(R.string.book, book.title, book.author));
        if (view instanceof CheckedTextView) {
            ((CheckedTextView) view).setChecked(book.checked);
            MixedLayout.fullWidth(view);
        }
    }
    // #endregion holder
}
