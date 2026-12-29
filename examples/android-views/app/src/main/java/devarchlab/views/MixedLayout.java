package devarchlab.views;

import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.recyclerview.widget.ConcatAdapter;
import androidx.recyclerview.widget.GridLayoutManager;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;
import androidx.recyclerview.widget.StaggeredGridLayoutManager;

final class MixedLayout {
    final SceneAdapter scenes = new SceneAdapter();
    private final ShelfAdapter shelf = new ShelfAdapter();
    private final BookAdapter catalog;
    private final LibraryState state;
    private final ConcatAdapter sections;
    boolean aligned;
    int columns = 2;

    // #region sections
    MixedLayout(LibraryState state) {
        this.state = state;
        catalog = new BookAdapter(id -> {
            state.toggle(id);
            updateQueue();
        });
        updateQueue();
        sections = new ConcatAdapter(shelf, scenes, catalog);
    }

    private void updateQueue() {
        shelf.cards = state.shelf();
        shelf.notifyItemChanged(0);
        catalog.submitList(state.catalog());
    }

    // #endregion sections

    // #region managers
    void install(RecyclerView list) {
        if (aligned) {
            GridLayoutManager grid = new GridLayoutManager(list.getContext(), columns);
            grid.setSpanSizeLookup(new GridLayoutManager.SpanSizeLookup() {
                @Override public int getSpanSize(int position) {
                    int local = position - shelf.getItemCount();
                    return local >= 0 && local < scenes.getItemCount() ? 1 : grid.getSpanCount();
                }
            });
            list.setLayoutManager(grid);
        } else {
            list.setLayoutManager(new StaggeredGridLayoutManager(
                    columns, RecyclerView.VERTICAL));
        }
        list.setAdapter(sections);
    }

    static void fullWidth(View item) {
        ViewGroup.LayoutParams params = item.getLayoutParams();
        if (params instanceof StaggeredGridLayoutManager.LayoutParams) {
            ((StaggeredGridLayoutManager.LayoutParams) params).setFullSpan(true);
        }
    }
    // #endregion managers

    // #region shelf
    static final class ShelfHolder extends RecyclerView.ViewHolder {
        final RecyclerView rail;
        final TextView heading;
        final BookAdapter picks = new BookAdapter(null);

        ShelfHolder(View view) {
            super(view);
            heading = view.findViewById(R.id.heading);
            rail = view.findViewById(R.id.rail);
            rail.setLayoutManager(new LinearLayoutManager(
                    view.getContext(), RecyclerView.HORIZONTAL, false));
            rail.setAdapter(picks);
        }
    }

    static final class ShelfAdapter extends RecyclerView.Adapter<ShelfHolder> {
        java.util.List<LibraryState.Book> cards;

        @Override public int getItemCount() { return 1; }

        @Override public ShelfHolder onCreateViewHolder(ViewGroup parent, int type) {
            return new ShelfHolder(LayoutInflater.from(parent.getContext())
                    .inflate(R.layout.shelf, parent, false));
        }

        @Override public void onBindViewHolder(ShelfHolder holder, int position) {
            fullWidth(holder.itemView);
            holder.heading.setText(cards.isEmpty()
                    ? holder.itemView.getResources().getString(R.string.empty)
                    : holder.itemView.getResources().getString(R.string.up_next, cards.size()));
            holder.rail.setVisibility(cards.isEmpty() ? View.GONE : View.VISIBLE);
            holder.picks.submitList(cards, () -> {
                if (!cards.isEmpty()) holder.rail.scrollToPosition(0);
            });
        }
    }
    // #endregion shelf
}
