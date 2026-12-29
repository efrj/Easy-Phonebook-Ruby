# frozen_string_literal: true

require_relative 'test_helper'
require 'rack/test'
require_relative '../app'

class AppTest < Minitest::Test
  include StorageIsolation
  include Rack::Test::Methods

  def app
    Sinatra::Application
  end

  def test_homepage_renders
    get '/'

    assert last_response.ok?
    assert_includes last_response.body, 'Easy Phonebook'
  end

  def test_new_contact_form_renders
    get '/contact/new'

    assert last_response.ok?
    assert_includes last_response.body, 'form_create'
  end

  def test_letter_listing_renders_with_and_without_contacts
    get '/letter/a'
    assert last_response.ok?
    assert_includes last_response.body, 'No contacts found'

    Contact.new.save('Amy Pond', 'amy@example.com', '1989-01-01', '9111-1111')

    get '/letter/a'
    assert last_response.ok?
    assert_includes last_response.body, 'AMY POND'
  end

  def test_letter_listing_rejects_invalid_letter
    get '/letter/..'
    assert_equal 404, last_response.status

    get '/letter/ab'
    assert_equal 404, last_response.status
  end

  def test_save_contact_creates_file_and_redirects_to_letter
    post '/contact/save', {
      contact_name: 'John Doe',
      contact_email: 'john@example.com',
      contact_birthdate: '1990-01-15',
      contact_phone_number: '9123-4567'
    }

    assert_equal 302, last_response.status
    assert_equal 'http://example.org/letter/j', last_response.location
    assert File.exist?(File.join(TEST_CONTACTS_DIR, 'j', 'john_doe.xml'))
  end

  def test_save_contact_with_blank_name_redirects_back_without_saving
    post '/contact/save', {
      contact_name: '  ',
      contact_email: 'john@example.com',
      contact_birthdate: '1990-01-15',
      contact_phone_number: '9123-4567'
    }

    assert_equal 302, last_response.status
    assert_empty Dir.glob(File.join(TEST_CONTACTS_DIR, '*'))

    follow_redirect!
    assert_includes last_response.body, 'Could not save the contact'
  end

  def test_edit_contact_updates_instead_of_duplicating
    Contact.new.save('John Doe', 'john@example.com', '1990-01-15', '9123-4567')

    post '/contact/save', {
      contact_name: 'John Doe',
      contact_email: 'john.doe@example.com',
      contact_birthdate: '1990-01-15',
      contact_phone_number: '9123-4567',
      letter_contact: 'j',
      xml_file: 'john_doe'
    }

    assert_equal 302, last_response.status
    files = Dir.glob(File.join(TEST_CONTACTS_DIR, 'j', '*.xml'))
    assert_equal 1, files.size
    assert_includes File.read(files.first), 'john.doe@example.com'
  end

  def test_show_contact_renders_form_for_existing_contact
    Contact.new.save('John Doe', 'john@example.com', '1990-01-15', '9123-4567')

    get '/contact/show/j/john_doe'

    assert last_response.ok?
    assert_includes last_response.body, 'John Doe'
  end

  def test_show_contact_returns_404_for_missing_or_invalid_contact
    get '/contact/show/j/nobody_here'
    assert_equal 404, last_response.status

    get '/contact/show/../j'
    assert_equal 404, last_response.status
  end

  def test_delete_contact_removes_file_and_redirects
    Contact.new.save('John Doe', 'john@example.com', '1990-01-15', '9123-4567')

    post '/contact/delete/j/john_doe'

    assert_equal 302, last_response.status
    assert_equal 'http://example.org/letter/j', last_response.location
    refute File.exist?(File.join(TEST_CONTACTS_DIR, 'j', 'john_doe.xml'))
  end

  def test_unknown_route_renders_not_found_page
    get '/no-such-page'

    assert_equal 404, last_response.status
    assert_includes last_response.body, '404'
  end
end
