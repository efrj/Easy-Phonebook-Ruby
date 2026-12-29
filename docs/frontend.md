# Frontend (Bootstrap 6)

The UI runs on **Bootstrap `6.0.0-alpha.2`**, pinned via CDN in
`views/layout.erb`:

```html
<link href="https://cdn.jsdelivr.net/npm/bootstrap@6.0.0-alpha.2/dist/css/bootstrap.min.css" rel="stylesheet">
<script type="module" src="https://cdn.jsdelivr.net/npm/bootstrap@6.0.0-alpha.2/dist/js/bootstrap.bundle.min.js"></script>
```

There is no jQuery: `public/assets/js/main.js` is vanilla JS (`fetch` +
native `<dialog>` API). Custom styling lives in
`public/assets/css/custom-styles.css`; the old vendored Bootstrap 4,
jQuery, Popper, Glyphicons, and Bootswatch files were deleted.

## Class mapping (what changed from Bootstrap 4)

| Before (v4) | Now (v6) | Where |
| --- | --- | --- |
| `btn btn-primary/success/...` | `btn-solid theme-primary/success/...` | All buttons |
| `btn btn-default` | `btn-outline theme-secondary` | Dialog close button |
| `alert alert-info/danger` | `alert theme-info/danger` | Flash messages |
| `text-muted` | `fg-muted` | Footer |
| `form-group` | `mb-3` + `form-label` | Forms |
| `close` + `data-dismiss` | `btn-close` + `data-bs-dismiss` | Alert/dismiss buttons |
| `data-toggle`, `data-target` | `data-bs-toggle`, `data-bs-target` | Navbar, dropdowns |
| `mr-auto` | `me-auto` | Navbar |
| `navbar-light` | `data-bs-theme="light"` | Navbar |
| `.modal` + custom backdrop | Native `<dialog class="dialog">` with `dialog-header/body/footer` | Contact edit dialog |

## How the edit dialog works

`views/list.erb` renders one `<dialog id="contactDialog">`. Clicking
View/Edit fetches `/contact/show/:letter/:file` into `.dialog-body` and
calls `showModal()`. The browser provides the backdrop (`::backdrop`),
focus handling, and Escape-to-close natively, which removed the old
custom-backdrop element and all modal z-index workarounds. Close buttons
use `data-close-dialog`; clicking the backdrop also closes.

Bootstrap's JS bundle still powers the navbar collapse, dropdowns, and
dismissible alerts declaratively. Note it is an ES-module build: it no
longer creates a global `bootstrap` object.

## Alpha caveats

- **6.0.0-alpha.2 is a pre-release** (Nov 2026); stable remains 5.3.x and no
  stable v6 date is announced. Classes or JS APIs may still change.
- The pinned CDN version keeps builds reproducible; review the
  [official migration guide](https://getbootstrap.com/docs/6.0/guides/migration/)
  before bumping to a newer alpha or the stable release.
- v6 targets modern browsers only (roughly Chrome/Edge 138+, Firefox 147+,
  Safari 26+). Older browsers may misrender layouts.
- If stability matters more than v6 features, switching the two CDN URLs to
  `bootstrap@5.3.9` requires re-applying the v5 class names listed above in
  reverse (notably `btn-*`, `alert-*`, and the `.modal` structure).
