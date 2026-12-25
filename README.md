# DevArchLab

[Read the handbook](https://devarchlab.github.io/) to explore six software architecture lessons through a reading list. Each diagram plays the JavaScript generator printed below it.

## Development

Use Node.js 22. Run `npm test` for the dependency-free scenario tests. To develop the site, run `npm ci` and `npm run dev`. Use `npm run build` followed by `npm run preview` for a production preview.

## Add a lesson

1. Put the example in `examples/`. Yield pairs of node index (left to right, starting at zero) and message.
2. Register its two scenarios in `docs/.vitepress/theme/scenarios.js` and assertions in `examples/flows.test.js`.
3. Create the Markdown page with a FlowTrace component and a VitePress snippet import. Add it to the sidebar in `docs/.vitepress/config.mjs` and the examples index.

## Publishing

GitHub Pages uses GitHub Actions. Pushes to main run the tests, build VitePress, and deploy only `docs/.vitepress/dist`. The deployment can also be started from the Publish handbook workflow.
