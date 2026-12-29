# Setup & Running

## Option 1: Docker (recommended)

Requirements: Docker and Docker Compose.

```bash
git clone <repository-url>
cd easy-phonebook-ruby
docker compose up --build
```

Open `http://localhost:4567`. Stop with `docker compose down`.

Contact data persists in the `phonebook-data` named volume, so contacts
survive container restarts. The project directory is bind-mounted, so code
changes apply after the app reloads (restart the container to be safe).

To run the test suite inside the container:

```bash
docker compose run --rm phonebook bundle exec rake test
```

To generate sample contacts inside the container:

```bash
docker compose run --rm phonebook bundle exec ruby seed.rb
```

## Option 2: Local Ruby

Requirements: Ruby 4.1 (see `.ruby-version`) with Bundler.

```bash
git clone <repository-url>
cd easy-phonebook-ruby
bundle install
ruby app.rb
```

Open `http://localhost:4567`.

Run tests and the seeder the same way:

```bash
bundle exec rake test
bundle exec ruby seed.rb
```

## Environment variables

| Variable | Default | Purpose |
| --- | --- | --- |
| `RACK_ENV` | `development` | `development`, `test`, or `production` |
| `SESSION_SECRET` | dev-only value | Signs session cookies. Must be **64+ characters** (rack-session requirement). Always set a random value in production |
| `CONTACTS_DIR` | `contacts/letters` | Where contact XML files are stored. The test suite points it at a temp directory |

Generate a production secret with:

```bash
ruby -rsecurerandom -e 'puts SecureRandom.hex(64)'
```
