# 2026-12-29 — Bootstrap 5 downgrade, formal theme, confirmation modals

## Highlights

- **Bootstrap 6.0.0-alpha.2 → 5.3.9** (latest stable v5, pinned CDN).
  Classes reverted to the v5 system (`btn btn-*`, `alert alert-*`,
  `text-muted`, `navbar-light`), the JS bundle is back to the classic
  script build (global `bootstrap` object restored), and the native
  `<dialog>` edit dialog became a standard Bootstrap `.modal` driven by
  `bootstrap.Modal`.
- **Formal solid theme.** All gradients are gone: solid navy `#2c3e50`
  (hover `#1a252f`) as the default color on a light `#eef2f7` background,
  solid dark red `#c0392b` for danger actions and alerts.
- **Confirmation modals.** The native `window.confirm()` is gone. Deletes
  and contact edits confirm through one generic `#confirmModal`
  (red `Delete` / navy `Save changes`), configured by `main.js` from each
  form's `data-confirm` attribute. For saves, the contact modal hides
  first and re-opens untouched if the user cancels, avoiding stacked
  modals.
- **Docs.** `docs/frontend.md` rewritten for Bootstrap 5 plus modal
  behavior; stale Bootstrap 6 references fixed in `README.md`,
  `docs/README.md`, and `docs/architecture.md`.

## Breaking changes

- Both modals must stay as direct children of `<body>` in
  `views/layout.erb`: nesting them inside `main.container` (a stacking
  context) makes Bootstrap's backdrop paint over the modal.
- `main.js` now requires the UMD `bootstrap` global; the v6 ES-module
  build does not provide it.

## Verification

- `node --check public/assets/js/main.js` — syntax OK.
- Static check: no `btn-solid`, `theme-*`, `fg-*`, `<dialog>`,
  `bootstrap@6`, `linear-gradient`, or live `window.confirm()` left in
  `views/` and `public/`.
- Live check still needed in a browser against the Docker container:
  `GET /` renders with Bootstrap 5.3.9, View/Edit opens the contact
  modal above the backdrop, Save and Delete each open the confirmation
  modal, cancelling a save restores the contact modal with the form
  untouched.
