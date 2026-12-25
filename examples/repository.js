export function* repository(offline) {
  const local = () => ['The Odyssey']
  const remote = () => ['The Odyssey', 'The Iliad']
  function* listBooks() {
    const read = offline ? local : remote
    yield [1, `Choose the ${offline ? 'local snapshot' : 'remote service'}.`]
    const books = read()
    yield [2, `Read ${books.join(' and ')}.`]
    yield [1, 'Return a list of titles from either source.']
    return books
  }
  yield [0, 'The shelf asks for a list of books.']
  const titles = yield* listBooks()
  yield [0, `Render ${titles.length} book${titles.length === 1 ? "" : "s"} on the shelf.`]
}
