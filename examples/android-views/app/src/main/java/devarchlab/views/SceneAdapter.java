package devarchlab.views;

import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;

import androidx.recyclerview.widget.RecyclerView;
import androidx.recyclerview.widget.StaggeredGridLayoutManager;

final class SceneAdapter extends RecyclerView.Adapter<SceneAdapter.Holder> {
    static final class Scene {
        final String name;
        final float ratio;
        final int color;

        Scene(String name, float ratio, int color) {
            this.name = name;
            this.ratio = ratio;
            this.color = color;
        }
    }

    private final Scene[] scenes = {
        new Scene("Arrakis", 1.39f, 0xff923a24),
        new Scene("Walden Pond", .82f, 0xff135b5c),
        new Scene("Ithaca", 1.08f, 0xff144b8f),
        new Scene("Thornfield", 1.26f, 0xff753850),
        new Scene("Concord", .76f, 0xff415b40),
        new Scene("Caladan", 1.12f, 0xff504681),
        new Scene("The Moors", .94f, 0xff722f41),
        new Scene("Aegean Sea", 1.32f, 0xff0b5967)
    };
    String expanded;

    static final class Holder extends RecyclerView.ViewHolder {
        final SceneTile tile;

        Holder(View root) {
            super(root);
            tile = root.findViewById(R.id.tile);
        }
    }

    @Override public int getItemCount() { return scenes.length; }

    @Override public Holder onCreateViewHolder(ViewGroup parent, int type) {
        return new Holder(LayoutInflater.from(parent.getContext())
                .inflate(R.layout.scene, parent, false));
    }

    // #region expand
    @Override public void onBindViewHolder(Holder holder, int position) {
        Scene scene = scenes[position];
        SceneTile tile = holder.tile;
        boolean open = scene.name.equals(expanded);
        tile.setSize(scene.ratio, open);
        tile.setText((open ? "−  " : "+  ") + scene.name);
        tile.setBackgroundColor(scene.color);
        tile.setContentDescription(tile.getResources().getString(
                open ? R.string.collapse : R.string.expand, scene.name));
        tile.setOnClickListener(v -> {
            if (holder.getBindingAdapterPosition() == RecyclerView.NO_POSITION) return;
            String previous = expanded;
            expanded = scene.name.equals(previous) ? null : scene.name;
            for (int i = 0; i < scenes.length; i++) {
                String name = scenes[i].name;
                if (name.equals(previous) || name.equals(expanded)) notifyItemChanged(i);
            }
            RecyclerView parent = (RecyclerView) holder.itemView.getParent();
            RecyclerView.LayoutManager manager = parent.getLayoutManager();
            if (manager instanceof StaggeredGridLayoutManager) {
                ((StaggeredGridLayoutManager) manager).invalidateSpanAssignments();
            }
        });
    }
    // #endregion expand
}
