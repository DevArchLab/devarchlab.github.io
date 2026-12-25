import test from 'node:test'
import assert from 'node:assert/strict'
import scenarios from '../docs/.vitepress/theme/scenarios.js'

const paths = {
  request: [['01210', /The Odyssey/], ['01210', /empty state/]],
  mvc: [['01210', /Remove bookmark/], ['01210', /Save book/]],
  mvvm: [['01210', /Remove bookmark/], ['01210', /Save book/]],
  repository: [['01210', /2 books/], ['01210', /1 book/]],
  cache: [['1012101', /The Odyssey/], ['1001', /The Odyssey/]],
  events: [['0122', /Notification/], ['012', /Shelf/]]
}
for (const [lesson, scenario] of Object.entries(scenarios)) {
  scenario.choices.forEach((choice, i) => {
    test(`${lesson} · ${choice}`, () => {
      const frames = Array.from(scenario.run(Boolean(i)))
      const [path, result] = paths[lesson][i]
      assert.equal(frames.map(frame => frame[0]).join(''), path)
      assert.match(frames.at(-1)[1], result)
      if (lesson === 'request') assert.match(frames[3][1], i ? /404/ : /200/)
    })
  })
}
