export function* events(muted) {
  const listeners = new Set(['Shelf', 'Notification'])
  if (muted) listeners.delete('Notification')
  yield [0, 'The reader saves The Odyssey.']
  const event = { type: 'book.saved', id: 42 }
  yield [1, `Publish ${event.type} to ${listeners.size} listener(s).`]
  for (const listener of listeners) {
    yield [2, `${listener} receives ${event.type} for book ${event.id}.`]
  }
}
