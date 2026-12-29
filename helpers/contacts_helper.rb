# frozen_string_literal: true

# View helpers that derive display values from a contact file path.
# Written as a plain module so views (via Sinatra's `helpers`) and the
# test suite can share the same implementation.
module ContactsHelper
  # "contacts/letters/a/john_doe.xml" -> "JOHN DOE"
  def contact_name(file)
    File.basename(file, '.xml').tr('_', ' ').upcase
  end

  # "contacts/letters/a/john_doe.xml" -> "a"
  def file_letter(file)
    File.basename(File.dirname(file))
  end

  # "contacts/letters/a/john_doe.xml" -> "john_doe"
  def file_name(file)
    File.basename(file, '.xml')
  end
end

# Register with Sinatra when loaded by the app; the test suite requires
# this file without Sinatra to unit-test the module in isolation.
helpers ContactsHelper if respond_to?(:helpers, true)
