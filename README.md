### Fallback for Raw Source: Direct CDN Import and Absolute Paths

If you open the raw source `index.html` (for example, if GitHub Pages is configured to serve the `main` branch directly), the browser may try to fetch files from `src/` and then fail to resolve imports. To make the repository usable when the raw source is served, we changed `src/main.js` to import Phaser directly from the Unpkg CDN ESM build and use absolute paths for scene imports (e.g., `/src/scenes/BootScene.js`). Still, the recommended approach is to serve the built bundle (see 'How to Build & Deploy').

Note: The direct CDN import and absolute paths are a convenience for the raw source only and are not intended to replace a built deployment (dist). For best performance and cross-browser behavior, always build and serve the `dist/` contents.

# Ninja Fight

A 2D multiplayer ninja fighting game built with Phaser 3 and Vite.

## Features
- **Multiplayer Support**: Supports up to 4 players via controllers.
- **Customization**: Choose your ninja's color in the intro screen.
- **Random Maps**: Fight in a randomly generated arena.
- **Combat**: Triple jump, attack, shield, and collect weapons.
- **Inventory**: Manage your collected items (6 slots on PC, 1 on controller).

## Controls

### Keyboard
- **WASD / Arrows**: Move
- **Space / W / Up**: Jump (Triple Jump available)
- **Shift**: Attack (Placeholder)

### Controller
- **Left Stick**: Move
- **A Button**: Jump
- **X/B Button**: Attack (Placeholder)

## Setup

1. Install dependencies:
   ```bash
   npm install
   ```

2. Run the development server:
   ```bash
   npm run dev
   ```

3. Open the game in your browser (usually `http://localhost:5173`).

## Development
- `src/scenes/`: Contains game scenes (Boot, Menu, Game, UI).
- `src/objects/`: Contains game objects like the Ninja class.
- `src/main.js`: Entry point and game configuration.

## Troubleshooting: 404 Errors on GitHub Pages

- Cause: When hosting on GitHub Pages, references that start with a leading slash (like `/src/main.js` or `/icon.png`) point to the root domain and will 404 when your site is served from `https://username.github.io/repo-name/`. Also, the repository alone isn't a proper build — you need to run Vite's build step and deploy the generated `dist/` artifacts.
- Fixes applied in this repo:
  - `vite.config.js` now sets `base: './'`, so built asset paths are relative and work when deployed under a subpath.
  - `index.html` uses relative paths for `icon.png` and `src/main.js`.

## How to Build & Deploy (GitHub Pages)

1. Install dependencies:
   ```powershell
   npm install
   ```

2. Build the site locally:
   ```powershell
   npm run build
   ```
   This will generate content into the `dist/` folder.

3. Test locally (optional, requires `serve` or `http-server`):
   ```powershell
   npx serve dist
   ```

4. Deploy to GitHub Pages using `gh-pages` (recommended):
   - Install `gh-pages` as a dev dependency and add the `deploy` script:

   ```powershell
   npm install --save-dev gh-pages
   npm set-script predeploy "npm run build"
   npm set-script deploy "gh-pages -d dist"
   npm run deploy
   ```

5. Alternatively, push `dist/` to `gh-pages` branch manually:
   ```bash
   git checkout --orphan gh-pages
   git --work-tree dist add --all
   git --work-tree dist commit -m "Deploy"
   git push origin gh-pages --force
   git checkout main
   ```

If you'd prefer not to add `gh-pages`, you can also use GitHub's repository settings to serve from the `gh-pages` branch or `dist/` as needed.

### Quick Upload: `GithubFiles` folder

If you just want a folder that contains all final built files ready for upload to GitHub (without running build scripts), I added a `GithubFiles` folder with the current `dist/` output. This folder contains `index.html` and `assets/` and is ready to copy as a site root in GitHub Pages:

1. Commit the `GithubFiles` folder in your repo (optional), or copy its contents to the `gh-pages` branch.
2. A sample deploy script is included in `GithubFiles/deploy_githubfiles_to_ghpages.ps1` — run it locally from the repo root to push the files to the `gh-pages` branch.

Note: `GithubFiles` is intended for manual uploads; if you want automatic deployment, use the GitHub Actions workflow or `npm run deploy`.

## Serving the `GithubFiles` bundle locally (avoid file:// CORS errors)

- If you open `index.html` in `GithubFiles` directly with your browser (using the `file://` protocol), the page will try to load scripts and the CSS from the `file:` origin and your browser will block those requests for security reasons. This will appear as CORS errors in the console:
   - "Access to script at 'file:///...' has been blocked by CORS policy"
   - "Failed to load resource: net::ERR_FAILED"

- To test and play the built site locally, serve the `GithubFiles` folder over HTTP. You can use the built-in script added to `package.json` or use Python's HTTP server:

**Using npm (preferred):**
```powershell
npm install
npm run serve-githubfiles
# Visit http://127.0.0.1:8081
```

**Using Python (if npm isn't available):**
```powershell
cd GithubFiles
python -m http.server 8081
# Visit http://127.0.0.1:8081
```

Both approaches serve the site with a proper `http` origin and will prevent the file:// CORS errors from happening.


### GitHub Pages Configuration Tips

- Make sure GitHub Pages is serving the `gh-pages` branch (or `gh-pages` branch created by the action) and **not** the repository root that points to the `main` branch with your source files. If GitHub Pages serves your source directly, the browser will attempt to import bare module specifiers like `phaser` from the source files and will throw `Failed to resolve module specifier "phaser"` because the browser can't resolve bare imports.
- If you prefer serving from the `main` branch, you can push the built `dist/` contents to a `docs/` folder and set the Pages source to `main` / `docs`.

### If you see "Failed to resolve module specifier 'phaser'"

The error means the browser tried to load the source `src/main.js` directly (which imports `phaser` as a bare specifier). Make sure you are serving the generated `dist/` content (Vite builds and bundles `phaser` into the generated files) instead of raw source files. To fix this, either:

- Use the automated deploy (`npm run deploy`) or the GitHub Action we added (builds & deploys `dist/` to `gh-pages`).
- Or locally run the dev server with `npm run dev` (uses Vite dev server and resolves bare imports).
- Or, if you must serve raw source, change your `src/main.js` to load Phaser from a URL-based ESM CDN instead of `'phaser'` (not recommended for builds):

```js
// src/main.js (not recommended for production)
import Phaser from 'https://cdn.jsdelivr.net/npm/phaser@3.90.0/dist/phaser-esm.js'
```

But again, the best approach is to build and serve the `dist/` bundle.
