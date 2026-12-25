export function* request(id) {
  const books = new Map([[42, 'The Odyssey']])
  yield [0, `GET /books/${id}`]
  yield [1, 'The API validates the book ID.']
  const title = books.get(id)
  yield [2, title ? 'Found one matching row.' : 'No matching row.']
  const status = title ? 200 : 404
  yield [1, `HTTP ${status} · ${title ?? 'Not found'}`]
  yield [0, title ? `Show “${title}”.` : 'Show an empty state.']
}
