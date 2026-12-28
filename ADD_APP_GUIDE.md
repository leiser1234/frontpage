# Adding a New App to `frontpage` (AI Model Handoff Guide)

Use this file when adding a new app or game to the `leiser1234` starting page.

## Locations & URLs

- **Local folder:** `S:\software projects\frontpage`
- **Main HTML file:** `S:\software projects\frontpage\index.html`
- **README file:** `S:\software projects\frontpage\README.md`
- **Publish script:** `S:\software projects\frontpage\upload-to-github.ps1`
- **GitHub repo:** `https://github.com/leiser1234/frontpage`
- **Live page:** `https://leiser1234.github.io/frontpage/`

## Steps to Add an App

1. **Insert a new `<article class="card">`** inside `<main id="appGrid" class="grid">` in `index.html` using the template below.
2. **Update filter pill counts** in `<div class="filters">` in `index.html`:
   - Increment `All (N)` by 1.
   - Increment the matching category pill by 1:
     - `data-category="games"` -> `Games (N)`
     - `data-category="creative"` -> `Creative (N)`
     - `data-category="tools"` -> `Tools &amp; Media (N)`
3. **Add the app to `README.md`** under the bulleted list.
4. **Verify & publish** (only run the upload script if the user asks to push):
   ```powershell
   powershell -ExecutionPolicy Bypass -File "S:\software projects\frontpage\upload-to-github.ps1" -CommitMessage "Add <App Name>"
   ```

## Card HTML Template (`index.html`)

Paste this before `</main>` inside `<main id="appGrid" class="grid">`:

```html
      <!-- N. App Name -->
      <article class="card" data-category="games" data-search="lowercase keywords repo name tags"
        style="--accent:#3b82f6; --accent-soft:rgba(59,130,246,0.22); --accent-border:rgba(59,130,246,0.54); --accent-shadow:rgba(37,99,235,0.45);">
        <div class="card-top">
          <div class="app-icon" aria-hidden="true">
            <svg viewBox="0 0 64 64" fill="none">
              <defs>
                <!-- IMPORTANT: Use a unique gradient id (e.g. ico-<slug>) -->
                <linearGradient id="ico-UNIQUE_SLUG" x1="0" y1="0" x2="64" y2="64" gradientUnits="userSpaceOnUse">
                  <stop offset="0%" stop-color="#1d4ed8"/>
                  <stop offset="100%" stop-color="#0f172a"/>
                </linearGradient>
              </defs>
              <rect width="64" height="64" rx="16" fill="url(#ico-UNIQUE_SLUG)"/>
              <!-- Custom 64x64 vector illustration matching the app's theme -->
            </svg>
          </div>
          <div class="card-badges">
            <span class="category-tag">Short Tag</span>
            <!-- Include this Repo link when the main card points to a live site (GitHub Pages / Vercel).
                 Omit it if the main card itself already points to github.com/leiser1234/<repo>. -->
            <a class="repo-link" href="https://github.com/leiser1234/REPO_NAME" target="_blank" rel="noopener noreferrer" title="View source on GitHub">
              <span>Repo</span>
              <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" aria-hidden="true"><path d="M7 17 17 7M7 7h10v10"/></svg>
            </a>
          </div>
        </div>
        <div class="card-body">
          <h2 class="card-title">
            <a class="card-link" href="https://leiser1234.github.io/REPO_NAME/" rel="noopener">App Display Title</a>
          </h2>
          <p class="card-desc">One concise sentence describing what the app or game does.</p>
        </div>
        <div class="card-footer">
          <span class="host-label">leiser1234.github.io/REPO_NAME</span>
          <span class="launch-cue">Play <span aria-hidden="true">&rarr;</span></span>
        </div>
      </article>
```

## Rules & Conventions

- **Primary URL (`card-link`):** Always point to the live app URL (usually `https://leiser1234.github.io/<repo>/`) when GitHub Pages or another host is live. Only point to `https://github.com/leiser1234/<repo>` if there is no hosted browser version.
- **No nested `<a>` tags:** Keep `.repo-link` inside `.card-badges` (above the stretched `.card-link::after` overlay via `z-index: 2`).
- **Unique SVG IDs:** Never reuse an existing `<linearGradient>` ID. Currently used IDs:
  `ico-mp3`, `ico-battles`, `ico-draw`, `ico-farhaul`, `ico-snow`, `ico-magnet`, `ico-matrix`, `ico-maps`, `ico-wwii`, `ico-traintrack`.
- **Self-contained:** Use inline SVG only (no external image URLs or CDN libraries). Keep the page zero-build so GitHub Pages serves `index.html` directly.
- **Kids Mode (`?kids=1`):** Browser games hosted on `https://leiser1234.github.io/...` automatically appear in the Kids Games Browser (`?kids=1`). For non-game downloads or repo-only tools, add `data-kids="false"` to the `<article class="card">` element so they stay hidden in Kids Mode.
- **Action cue text (`launch-cue`):** Use `Play` for games, `Draw` / `Create` for creative apps, `Launch` / `Open` for tools, and `Open Repo` if linking to a GitHub repo.

## Quick Prompt for Another AI Model

> Read `S:\software projects\frontpage\ADD_APP_GUIDE.md` and add my new app **<App Name>** (`https://leiser1234.github.io/<repo>/`, repo `https://github.com/leiser1234/<repo>`) to the front page, then run `upload-to-github.ps1`.
