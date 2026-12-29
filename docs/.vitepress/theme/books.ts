export const books = [
  { id: 40, title: 'Dune', author: 'Frank Herbert' },
  { id: 41, title: 'Walden', author: 'Henry David Thoreau' },
  { id: 42, title: 'The Odyssey', author: 'Homer' },
  { id: 43, title: 'Jane Eyre', author: 'Charlotte Brontë' }
] as const

export type Book = typeof books[number]
export type BookId = Book['id']
