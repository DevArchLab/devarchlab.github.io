<p class="chapter">Data access · 01</p>

# Repository pattern

Switch the reading list offline. The shelf keeps using the same operation while the repository chooses where to get the titles.

<FlowTrace lesson="repository" />

## Keep a stable interface

The shelf needs titles. The repository promises an array of strings, regardless of whether a remote service or a local snapshot provides it. Only the repository needs to know which source is available.

## Read the code

Both sources are functions so the example is deterministic. The outer generator delegates to `listBooks` with `yield*`, then receives the returned array.

<<< @/../examples/repository.js

## Spot the missing title

Choose **Offline** and compare the final count. The local copy predates the addition of *The Iliad*. Returning the same data type makes the view simpler, but it says nothing about freshness.

::: details How could the shelf show when the list was last updated?
Return an object with titles and a timestamp. Keep the timestamp from the last successful refresh alongside the snapshot, so opening it offline never makes old data look new.
:::

For a different way to reuse a previous read, explore [cache-aside](/patterns/cache).
