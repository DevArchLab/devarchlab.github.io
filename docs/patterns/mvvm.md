<p class="chapter">UI architecture · 02</p>

# Model–View–ViewModel

Bind a bookmark button to a value that the view model derives from the book. See how the same tap works without a controller issuing a render command.

<FlowTrace lesson="mvvm" />

## Derive the label

The model stores one fact, whether the reader saved this book. The view model turns that fact into a label. The view sends a toggle command and reads the label again when the state changes.

## Read the code

A getter keeps the label consistent with the flag. This small example reads the getter explicitly. A reactive UI would subscribe to changes and trigger that read automatically.

<<< @/../examples/mvvm.js

## Compare with MVC

In [the controller version](/patterns/mvc), the tap handler decides when to update the label. Here, a test can ask the view model for its label before any tap happens.

::: details What happens if you store the label separately?
A second write becomes necessary after every change. If a background sync updates only the saved flag, the label can become stale. A computed label removes that extra write.
:::
