package devarchlab.views;

import android.content.Context;
import android.util.AttributeSet;
import android.widget.TextView;

public final class SceneTile extends TextView {
    private float ratio;
    private boolean expanded;

    public SceneTile(Context context, AttributeSet attrs) {
        super(context, attrs);
    }

    // #region size
    void setSize(float ratio, boolean expanded) {
        this.ratio = ratio;
        this.expanded = expanded;
        requestLayout();
    }

    @Override protected void onMeasure(int widthSpec, int heightSpec) {
        super.onMeasure(widthSpec, heightSpec);
        float dp = getResources().getDisplayMetrics().density;
        float base = Math.max(getMeasuredWidth(), 120 * dp);
        int target = Math.round(base * ratio + (expanded ? 84 * dp : 0));
        int height = Math.max(target, getMeasuredHeight());
        setMeasuredDimension(getMeasuredWidth(), resolveSize(height, heightSpec));
    }
    // #endregion size
}
