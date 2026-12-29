# Architecture

Easy Phonebook is a small [Sinatra](https://sinatrarb.com) app (classic
style) with file-based persistence: every contact is one XML file, grouped
by the first letter of the name. There is no database.

## Routes (`app.rb`)

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/` | Homepage with the A–Z grid (`views/index.erb`) |
| `GET` | `/contact/new` | New-contact form (`views/new.erb`) |
| `POST` | `/contact/save` | Create a contact, or replace one when `letter_contact` + `xml_file` are present |
| `GET` | `/letter/:letter` | Contacts for one letter (`views/list.erb`) |
| `GET` | `/contact/show/:letter/:file` | Contact form as an HTML fragment for the edit dialog (`views/show.erb`, no layout) |
| `POST` | `/contact/delete/:letter/:file` | Delete a contact |

Unknown routes and missing contacts render `views/not_found.erb` with a 404
status. Invalid letters (anything but a single A–Z character) also 404, and
invalid input on save re-renders the previous page with a `flash[:error]`
message instead of raising.

## Storage layout

```
contacts/letters/<letter>/<normalized_name>.xml
```

Example (`contacts/letters/j/john_doe.xml`):

```xml
<?xml version="1.0" encoding="UTF-8"?>
<contact>
  <name>John Doe</name>
  <email>john@example.com</email>
  <birthdate>1990-01-15</birthdate>
  <phone_number>+1234567890</phone_number>
</contact>
```

Names normalize to file names by lowercasing, turning whitespace into
underscores, and dropping anything outside `[a-z0-9_-]`, so
`Mary O'Kelly-Smith` becomes `mary_okelly-smith.xml`. Inputs containing
path separators, `..`, or null bytes are rejected with `ArgumentError`.

## Key classes

- `Contact` (`models/contact.rb`) — all XML persistence: `save`, `update`,
  `find`, `find_all`, `drop_file`. `Contact.storage_root` (overridable via
  `CONTACTS_DIR`) keeps tests off real data. `update` saves the new version
  before deleting the old file, so a failed edit never loses the original.
- `ContactsHelper` (`helpers/contacts_helper.rb`) — view helpers that derive
  display names, letters, and file keys from a contact path. A plain module,
  unit-tested in isolation.
- `seed.rb` — generates exactly 50 random sample contacts with ISO-8601
  birthdates (`bundle exec ruby seed.rb`).

## Request flows

**Create:** `GET /contact/new` → form → `POST /contact/save` →
`Contact#save` → 302/303 to `/letter/<letter>` with `flash[:notice]`.

**Edit:** letter page → edit button fetches `GET /contact/show/:letter/:file`
into the contact modal → submit asks for confirmation in the generic
confirmation modal → posts to `/contact/save` with hidden
`letter_contact`/`xml_file` → `Contact#update` → redirect.

**Delete:** letter page → delete form asks for confirmation in the generic
confirmation modal → posts to `/contact/delete/:letter/:file` →
`Contact#drop_file` → redirect back to the letter page.
