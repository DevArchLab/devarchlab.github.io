<p class="chapter">Foundations · 01</p>

# The request lifecycle

Open a book on your reading list. Follow the request from the browser to the database and back, then try a book that’s missing.

<FlowTrace lesson="request" />

## Who does what?

**The client** knows which book you selected. It sends `GET /books/42` and waits for a response. It has no reason to know how the catalog stores its books.

**The API** translates between HTTP and the catalog. It checks the ID, asks for one row and chooses a status code. If the book exists, the API returns `200` with a title. If the lookup returns no row, it sends `404`.

**The database** answers a narrower question. Is there a row with this ID? The API decides what that answer means for the reader.

## Read the code

This is the generator behind the diagram. Each `yield` gives the player a node number and a message. A JavaScript map stands in for the database, so you can try both paths without sending a network request.

<<< @/../examples/request.js

## Try a missing book

Switch to **Missing** and step forward. Both paths visit the same components in the same order. The first difference after the request ID appears at the database, and the first HTTP difference appears at the API.

::: details What should happen if the database times out?
An unavailable database gives us no evidence about whether a book exists. The API could return a temporary failure such as `503`. The client can offer a retry and keep the book on the shelf.
:::

## Go further

Explore the [six code examples](/examples) or jump to [cache-aside](/patterns/cache) to see how a second request can skip the database entirely.
