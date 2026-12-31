# DevArchLab

[Read the handbook](https://devarchlab.github.io/) to compare lists, grids, waterfall layouts and video playback across iOS, Android and the web.

The site builds from `docs/`. Retired lessons are preserved in `docs-archive/` outside the published site.

## Development

Use Node.js 22. Run `npm test` for the dependency-free scenario tests.

### Run the handbook locally

From the repository root, run `npm ci` on first setup or after the lockfile changes. Choose one of the following modes, then open [http://127.0.0.1:4298](http://127.0.0.1:4298). Press **Ctrl+C** in the terminal to stop the server before switching modes.

**Development** updates the browser as you edit the lessons.

```sh
npm run dev -- --host 127.0.0.1 --port 4298 --strictPort
```

**Production preview** serves the built handbook. Rebuild after editing to see your changes.

```sh
npm run build
./node_modules/.bin/vite preview --outDir docs/.vitepress/dist --host 127.0.0.1 --port 4298 --strictPort
```

Both `dev` and `build` use the `zip` command to package the Java and XML sample from `examples/android-views/`. After editing the sample with the dev server running, run `npm run sample:android` to refresh the download.

## Add an implementation

1. Create the lesson pages under a new directory in `docs/`. Include `<TechnologyNav />` above the title.
2. Add one entry to `implementations` in `docs/.vitepress/lessons.mjs`. Map each topic ID to the page filename without its extension.
3. Run the build and check that switching technology keeps the same topic and switching topics keeps the same technology.

## Publishing

GitHub Pages uses GitHub Actions. Pushes to main run the tests, build VitePress, and deploy only `docs/.vitepress/dist`. The deployment can also be started from the Publish handbook workflow.
