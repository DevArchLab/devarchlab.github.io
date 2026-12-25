export function* cache(warm) {
  const entries = new Map(warm ? [[42, 'The Odyssey']] : [])
  yield [1, 'The API needs book 42.']
  yield [0, 'Look for book 42 in the cache.']
  if (!entries.has(42)) {
    yield [1, 'Cache miss. The API asks the database.']
    const title = 'The Odyssey'
    yield [2, `Read “${title}” from storage.`]
    entries.set(42, title)
    yield [1, 'The API stores the result in the cache.']
  }
  yield [0, 'Book 42 is in the cache.']
  yield [1, `Return “${entries.get(42)}” to the reader.`]
}
