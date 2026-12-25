<p class="chapter">Data access · 02</p>

# Cache-aside

Look up the same book with an empty cache and a populated one. Count how many times the database lights up.

<FlowTrace lesson="cache" />

## Compare the paths

On a **cold** read, the API looks in memory, misses, reads the database and stores the result. On a **warm** read, the cached value is enough. Both return the same title.

## Read the code

Each run starts with a fresh map so that replaying the cold path always shows a miss. In a service, entries would survive across requests.

<<< @/../examples/cache.js

## When a title changes

An editor corrects a typo in the database. The next reader may still get the old title from memory. Decide how long that is acceptable before caching a field.

::: details How could you reduce stale reads?
Evict the book’s cache entry after a successful write. Set an expiry as a fallback if that eviction fails. A concurrent reader can still repopulate an older value, so strict freshness may require bypassing the cache.
:::

Compare the database visit with [the original request](/).
