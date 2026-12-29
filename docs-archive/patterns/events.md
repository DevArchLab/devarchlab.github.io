<p class="chapter">Messaging · 01</p>

# Publish–subscribe

Save a book once and let two listeners respond. Mute notifications to see how the shelf still receives the event.

<FlowTrace lesson="events" />

## Separate the listeners

The publisher announces that the reader saved book 42. The event bus decides who receives the announcement. The shelf updates a count, while the notification listener can show a confirmation.

## Read the code

This in-memory bus delivers events synchronously. Switch to **Muted** to remove the notification listener before dispatch. The payload stays the same.

<<< @/../examples/events.js

## What if delivery fails?

The loop has no retry mechanism. If a real handler threw an exception, later handlers could miss the event. Separate error handling per subscriber can keep one failure from blocking the others.

::: details What if the same event arrives twice?
A shelf that increments a counter on every delivery can overcount. Store the saved book IDs in a set and derive the count from its size. Adding the same ID twice leaves the count unchanged.
:::

Return to the [code examples](/examples) to run the scenarios locally.
