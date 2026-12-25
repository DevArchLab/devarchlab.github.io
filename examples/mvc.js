export function* mvc(saved) {
  const book = { saved }
  yield [0, 'The reader taps the bookmark.']
  yield [1, 'The controller calls toggle on the book.']
  book.saved = !book.saved
  yield [2, `The book now has saved = ${book.saved}.`]
  const label = book.saved ? 'Remove bookmark' : 'Save book'
  yield [1, `The controller tells the view to show “${label}”.`]
  yield [0, `The button reads “${label}”.`]
}
