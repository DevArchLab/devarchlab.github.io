<p class="chapter">UI architecture · 01</p>

# Model–View–Controller

Tap a bookmark. In this version of MVC, the controller updates the book and tells the view which action to offer next.

<FlowTrace lesson="mvc" />

## Follow the tap

The **view** owns the button. The **controller** handles the tap. The **model** holds the saved flag. Switch to **Remove** to start with a saved book.

The button names the next action. After saving, the label becomes “Remove bookmark” even though the model now says `saved = true`.

## Read the code

The controller chooses a label immediately after changing the model. The final frame represents its instruction to the view.

<<< @/../examples/mvc.js

## Try a second view

Imagine the shelf and the book detail screen are both visible. The controller updates the detail button. What happens to the shelf icon?

::: details Check your reasoning
Nothing in this controller updates the shelf. You could notify the shelf about the change, or let both views observe shared state. Decide who owns that state before adding another controller.
:::

Compare the same tap in [MVVM](/patterns/mvvm). Watch where the label is calculated.
