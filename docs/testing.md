# Testing

The suite uses [Minitest](https://github.com/minitest/minitest) for units and
[Rack::Test](https://github.com/rack/rack-test) for HTTP-level route tests.
`rake test` (the default rake task) runs everything in `test/**/*_test.rb`.

```bash
bundle exec rake test        # local Ruby
bundle exec rake             # same (default task)
docker compose run --rm phonebook bundle exec rake test   # Docker
```

## Layout

| File | Covers |
| --- | --- |
| `test/test_helper.rb` | Suite setup: temp `CONTACTS_DIR`, storage wipe between tests |
| `test/contact_test.rb` | `Contact`: save/find/update/delete, validations, sorting, Unicode names, traversal rejection |
| `test/app_test.rb` | Routes: pages, redirects, 404s, create/edit/delete flows |
| `test/contacts_helper_test.rb` | `ContactsHelper` path helpers, including custom storage roots |

## Isolation rules

1. **Never touch real data.** `test_helper.rb` points `CONTACTS_DIR` at a
   unique temp directory (removed after the run) and wipes it before every
   test, so tests are order-independent.
2. **Do not require the app from `test_helper.rb`.** Only `test/app_test.rb`
   requires `app.rb`. (Requiring `helpers/contacts_helper.rb` early would
   mark it loaded and skip its Sinatra registration — see the NOTE there.)

## Adding tests

- Model behavior → `test/contact_test.rb` with plain `Contact.new` calls.
- New route or redirect → `test/app_test.rb` with `get`/`post` +
  `last_response` assertions.
- New helper → `test/contacts_helper_test.rb` by including the module.

Keep the suite fast and hermetic: no network, no real filesystem paths
outside the temp dir, no depending on seed data.
