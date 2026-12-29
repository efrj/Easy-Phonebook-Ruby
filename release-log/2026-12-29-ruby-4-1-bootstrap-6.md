# 2026-12-29 — Ruby 4.1, Bootstrap 6, hardening, tests, docs

## Highlights

- **Ruby 3.3 → 4.1.** Docker base image is now `ruby:4.1-slim`, with the
  requirement pinned in `Gemfile` (`~> 4.1.0`) and `.ruby-version`.
  Resolves Sinatra 4.2.2, Puma 6.6.1, rack 3.2.
- **Bootstrap 4.1 → 6.0.0-alpha.2** (pinned CDN). Buttons, alerts, colors,
  and dismiss controls use the v6 class system (`btn-solid theme-*`,
  `alert theme-*`, `fg-*`, `btn-close`, `data-bs-*`). jQuery and Popper are
  gone; `main.js` is vanilla JS.
- **Native edit dialog.** The Bootstrap modal became a `<dialog>` element,
  so the browser handles backdrop, focus, and Escape. Deleted the custom
  backdrop, z-index hacks, and ~23k lines of vendored v4/jQuery assets.
- **Backend hardening.** Fixed `downcase!` returning nil for lowercase
  names, blocked path traversal in letter/file params, made edits
  save-before-delete (failed edits keep the original), added a 404 page,
  POST-only deletes, and `flash[:error]` feedback.
- **Test suite.** 31 Minitest + Rack::Test tests (`bundle exec rake test`)
  run against an isolated temp `CONTACTS_DIR`.
- **Docs.** New `docs/` guides (setup, architecture, testing, frontend) and
  this `release-log/`; refreshed `README.md`.

## Breaking changes

- Requires Ruby 4.1+ and modern browsers (Bootstrap 6 targets roughly
  Chrome/Edge 138+, Firefox 147+, Safari 26+).
- `GET /contact/delete/:letter/:file` is removed; deletes are `POST` forms.
- `SESSION_SECRET` must be 64+ characters (rack-session 2.x refuses to boot
  otherwise). The default is dev-only — set a random value in production.
- Bootstrap 6 is **alpha**: class names or JS APIs may shift before stable.
  See `docs/frontend.md` before bumping the pinned CDN version.
- `seed.rb` now creates exactly 50 contacts (was 51) with ISO-8601
  birthdates, and new/edit forms accept birthdates from 1900-01-01 through
  today (the 2001 cap is gone).

## Verification

All run against the Docker image built from this commit:

- `docker build -t easy-phonebook:verify .` — success on `ruby:4.1-slim`.
- `bundle exec rake test` — **31 runs, 85 assertions, 0 failures, 0 errors**.
- Smoke test on a live container: `GET /` → 200 (v6 markup present),
  `GET /contact/new` → 200, `POST /contact/save` → redirect to `/letter/s`,
  letter page lists the contact with dialog markup, `GET` show → 200,
  `POST` delete → redirect, show-after-delete → 404, `/letter/12` → 404.
- `CONTACTS_DIR=/tmp/seed-check bundle exec ruby seed.rb` — exactly
  50 XML files created.
