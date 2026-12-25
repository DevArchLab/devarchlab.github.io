export function* mvvm(saved) {
  const book = { saved }
  const viewModel = {
    toggle() { book.saved = !book.saved },
    get label() { return book.saved ? 'Remove bookmark' : 'Save book' }
  }
  yield [0, 'The reader taps the bookmark.']
  yield [1, 'The view calls viewModel.toggle().']
  viewModel.toggle()
  yield [2, `The book now has saved = ${book.saved}.`]
  yield [1, `The derived label is “${viewModel.label}”.`]
  yield [0, `The view reads “${viewModel.label}” from the binding.`]
}
