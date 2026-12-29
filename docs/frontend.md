# Frontend (Bootstrap 5)

The UI runs on **Bootstrap `5.3.9`** (latest stable v5), pinned via CDN in
`views/layout.erb`:

```html
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js"></script>
```

There is no jQuery: `public/assets/js/main.js` is vanilla JS (`fetch` +
the global `bootstrap.Modal` API from the UMD bundle). Custom styling lives
in `public/assets/css/custom-styles.css`; the old vendored Bootstrap 4,
jQuery, Popper, Glyphicons, and Bootswatch files were deleted.

## Visual identity

Formal theme, no gradients: solid navy `#2c3e50` (hover `#1a252f`) as the
default color on a light `#eef2f7` background, with solid dark red `#c0392b`
(hover `#922b21`) reserved for danger actions and alerts.

## Class reference (Bootstrap 5 names)

| Element | Classes | Where |
| --- | --- | --- |
| Buttons | `btn btn-primary/success/danger/secondary` | All buttons |
| Alerts | `alert alert-info/danger` | Flash messages |
| Muted text | `text-muted` | Footer |
| Forms | `mb-3` + `form-label` | Forms |
| Dismiss buttons | `btn-close` + `data-bs-dismiss` | Alert/modal close buttons |
| Toggles | `data-bs-toggle`, `data-bs-target` | Navbar, dropdowns |
| Navbar spacing | `me-auto` | Navbar |
| Light navbar | `navbar-light` | Navbar |
| Contact dialog | `.modal` + `modal-dialog/header/body/footer` | Contact edit modal |

## How the edit modal works

`views/layout.erb` renders one `<div class="modal" id="contactModal">` as a
direct child of `<body>`. This placement is required: nesting the modal
inside `main.container` (which creates its own stacking context) makes
Bootstrap's backdrop paint over the modal. Clicking View/Edit fetches
`/contact/show/:letter/:file` into `.modal-body` and calls
`bootstrap.Modal.show()`. Bootstrap's JS bundle also powers the navbar
collapse, dropdowns, dismissible alerts, and the modal backdrop
declaratively.

## How the confirmation modal works

Delete and save actions confirm through a second, generic modal
(`#confirmModal`, also a direct child of `<body>` in `views/layout.erb`)
instead of the native `window.confirm()`. Any form with a `data-confirm`
attribute is intercepted by a delegated `submit` listener in `main.js`
(delegated because the edit form is loaded later via `fetch`):

| `data-confirm` | Form | Confirm button |
| --- | --- | --- |
| `delete` | Delete form in `views/list.erb` (contact name via `data-contact-name`) | Red `Delete` |
| `save` | Edit form in `views/show.erb` | Navy `Save changes` |

The delete form sits inline in the page, so the confirm modal opens
directly. The edit form lives inside the contact modal, and stacked
modals share one backdrop and misbehave — so for a save, the contact
modal is hidden first and the confirm modal opens on its
`hidden.bs.modal` event; cancelling re-opens the contact modal with the
untouched form. Confirming calls the native `form.submit()`, which skips
the delegated listener (no loop) and performs the regular POST.
