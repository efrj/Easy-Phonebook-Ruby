# Easy Phonebook Ruby

A simple and elegant phonebook application built with Ruby and Sinatra framework. This project demonstrates core web development concepts including CRUD operations, XML data persistence, and modern UI design.

## Features

- Create, read, update, and delete contacts
- Alphabetical organization of contacts by first letter
- No database required - contacts stored as XML files
- Formal navy-blue UI with Bootstrap 5 (solid colors, no gradients)
- Responsive design with mobile support
- Bootstrap modals for viewing/editing contacts, plus confirmation modals for save/delete (no jQuery)
- Flash messages for user feedback, including error reporting
- Custom 404 page
- Docker support for easy deployment
- Unit and route test suite (Minitest + Rack::Test)

## Technology Stack

- **Ruby 4.1** - Programming language
- **Sinatra 4** - Lightweight web framework
- **Nokogiri** - XML parsing and manipulation
- **Bootstrap 5.3.9** - UI framework (pinned CDN, see [docs/frontend.md](docs/frontend.md))
- **Vanilla JS + fetch** - DOM interaction and modal loading (jQuery removed)
- **Font Awesome 4.7.0** - Icon library
- **Puma** - Web server
- **Docker** - Containerization

## Project Structure

```
easy-phonebook-ruby/
├── app.rb                      # Main application file with routes
├── Gemfile                     # Ruby dependencies
├── .ruby-version               # Pinned Ruby version (4.1.0)
├── Rakefile                    # Default `rake test` task
├── Dockerfile                  # Docker container configuration
├── docker-compose.yml          # Docker Compose orchestration
├── seed.rb                     # Sample data generator (50 contacts)
├── models/
│   └── contact.rb             # Contact model with XML operations
├── helpers/
│   └── contacts_helper.rb     # View helper methods (ContactsHelper module)
├── views/
│   ├── layout.erb             # Master layout template (Bootstrap 5 + modals)
│   ├── index.erb              # Homepage with alphabet grid
│   ├── list.erb               # Contact listing by letter + delete forms
│   ├── new.erb                # New contact form
│   ├── show.erb               # Edit contact form (modal fragment)
│   └── not_found.erb          # Custom 404 page
├── test/
│   ├── test_helper.rb         # Suite setup with isolated temp storage
│   ├── contact_test.rb        # Model unit tests
│   ├── app_test.rb            # Route tests
│   └── contacts_helper_test.rb # Helper unit tests
├── docs/                       # Setup, architecture, testing, frontend guides
├── release-log/                # Dated release notes
├── public/
│   └── assets/
│       ├── css/               # Custom stylesheets (Bootstrap via CDN)
│       ├── js/                # Vanilla JS interactions
│       └── font-awesome/      # Font Awesome assets
└── contacts/
    └── letters/               # XML files organized by letter
```

## Installation & Running

### Option 1: Using Docker (Recommended)

1. Make sure Docker and Docker Compose are installed on your system

2. Clone the repository:
```bash
git clone <repository-url>
cd easy-phonebook-ruby
```

3. Build and run with Docker Compose:
```bash
docker compose up --build
```

4. Access the application at `http://localhost:4567`

5. To stop the application:
```bash
docker compose down
```

### Option 2: Local Installation

1. Make sure Ruby 4.1+ is installed on your system (see `.ruby-version`)

2. Clone the repository:
```bash
git clone <repository-url>
cd easy-phonebook-ruby
```

3. Install dependencies:
```bash
bundle install
```

4. Run the application:
```bash
ruby app.rb
```

5. Access the application at `http://localhost:4567`

More details, including environment variables (`SESSION_SECRET`,
`CONTACTS_DIR`, `RACK_ENV`), are in [docs/setup.md](docs/setup.md).

## Usage

### Creating a Contact

1. Click on "Create new contact" in the navigation bar
2. Fill in the contact details (name, email, birthdate, phone number)
3. Click "Registering"
4. The contact will be saved and organized alphabetically

### Viewing Contacts

1. On the homepage, click on any letter (A-Z) to view contacts
2. Alternatively, use the letter dropdowns in the navigation bar
3. Click "View / Edit" to see contact details in a dialog

### Editing a Contact

1. Navigate to a contact and click "View / Edit"
2. Modify the contact information in the modal
3. Click "Save Changes" and confirm in the confirmation modal
4. The original contact will be updated (renames move it to the right letter)

### Deleting a Contact

1. Navigate to a contact
2. Click "Delete" and confirm in the confirmation modal
3. The contact will be permanently removed

## Data Persistence

Contacts are stored as XML files in the `contacts/letters/` directory, organized by the first letter of the contact's name. Each contact is saved in a separate XML file with the following structure:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<contact>
  <name>John Doe</name>
  <email>john@example.com</email>
  <birthdate>1990-01-15</birthdate>
  <phone_number>+1234567890</phone_number>
</contact>
```

When using Docker, contact data is persisted in a named volume (`phonebook-data`) to ensure data survives container restarts.

## Testing

```bash
bundle exec rake test   # or: docker compose run --rm phonebook bundle exec rake test
```

The suite (31 tests) covers the model, the routes, and the helpers, and runs
against an isolated temporary directory so real contact data is never
touched. See [docs/testing.md](docs/testing.md).

## Documentation

- [docs/setup.md](docs/setup.md) - Running with Docker or local Ruby
- [docs/architecture.md](docs/architecture.md) - Routes, flows, and storage
- [docs/testing.md](docs/testing.md) - Test suite guide
- [docs/frontend.md](docs/frontend.md) - Bootstrap 5 notes, class reference, and modal behavior
- [release-log/](release-log/) - Dated release notes

## Development

This project was created for educational purposes to demonstrate:

- Ruby web development with Sinatra
- XML data manipulation with Nokogiri
- RESTful routing patterns
- Server-side rendering with ERB templates
- Fetch API with the native dialog element
- CSS custom properties and modern design
- Docker containerization
- Unit and route testing with Minitest and Rack::Test

## License

This project is provided as-is for educational purposes.

## Contributing

Feel free to fork this project and submit pull requests with improvements.
