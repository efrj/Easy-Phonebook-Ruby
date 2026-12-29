# frozen_string_literal: true

require_relative 'test_helper'

class ContactTest < Minitest::Test
  include StorageIsolation

  def test_save_creates_xml_under_letter_directory_and_returns_letter
    letter = Contact.new.save('John Doe', 'john@example.com', '1990-01-15', '9123-4567')

    assert_equal 'j', letter
    path = File.join(TEST_CONTACTS_DIR, 'j', 'john_doe.xml')
    assert File.exist?(path), "expected #{path} to exist"

    doc = Nokogiri::XML(File.read(path))
    assert_equal 'John Doe', doc.at_xpath('//name').text
    assert_equal 'john@example.com', doc.at_xpath('//email').text
    assert_equal '1990-01-15', doc.at_xpath('//birthdate').text
    assert_equal '9123-4567', doc.at_xpath('//phone_number').text
  end

  def test_save_with_lowercase_name_does_not_crash
    letter = Contact.new.save('alice', 'alice@example.com', '1995-05-05', '9111-2222')

    assert_equal 'a', letter
    assert File.exist?(File.join(TEST_CONTACTS_DIR, 'a', 'alice.xml'))
  end

  def test_save_sanitizes_file_name
    Contact.new.save("Mary O'Kelly-Smith", 'mary@example.com', '1988-08-08', '9333-4444')

    assert File.exist?(File.join(TEST_CONTACTS_DIR, 'm', 'mary_okelly-smith.xml'))
  end

  def test_save_rejects_blank_attributes
    assert_raises(ArgumentError) { Contact.new.save('  ', 'a@b.c', '2000-01-01', '1') }
    assert_raises(ArgumentError) { Contact.new.save('Ann', '  ', '2000-01-01', '1') }
    assert_raises(ArgumentError) { Contact.new.save('Ann', 'a@b.c', '  ', '1') }
    assert_raises(ArgumentError) { Contact.new.save('Ann', 'a@b.c', '2000-01-01', nil) }
    assert_empty Dir.glob(File.join(TEST_CONTACTS_DIR, '*'))
  end

  def test_save_rejects_name_not_starting_with_a_letter
    assert_raises(ArgumentError) { Contact.new.save('3M Company', 'x@y.z', '2000-01-01', '1') }
    assert_raises(ArgumentError) { Contact.new.save('_hidden', 'x@y.z', '2000-01-01', '1') }
  end

  def test_save_accepts_unicode_letter_names
    letter = Contact.new.save('Élodie Martin', 'elodie@example.com', '1992-02-02', '9555-6666')

    assert_equal 'é', letter
    assert File.exist?(File.join(TEST_CONTACTS_DIR, 'é', 'lodie_martin.xml'))
  end

  def test_find_all_returns_sorted_files
    Contact.new.save('Zed Stone', 'z@example.com', '1990-01-01', '1')
    Contact.new.save('Zara Stone', 'z@example.com', '1990-01-01', '1')

    files = Contact.new.find_all('z')

    assert_equal %w[zara_stone zed_stone], files.map { |f| File.basename(f, '.xml') }
  end

  def test_find_all_returns_empty_array_for_unknown_letter
    assert_equal [], Contact.new.find_all('q')
  end

  def test_find_returns_document_with_contact_fields
    Contact.new.save('Bob Lee', 'bob@example.com', '1985-03-03', '9777-8888')

    doc = Contact.new.find('b', 'bob_lee')

    assert_equal 'Bob Lee', doc.at_xpath('//name').text
    assert_equal 'bob@example.com', doc.at_xpath('//email').text
  end

  def test_find_returns_nil_for_missing_file
    assert_nil Contact.new.find('b', 'nobody_here')
  end

  def test_update_replaces_contact_and_removes_old_file
    contact = Contact.new
    contact.save('John Doe', 'john@example.com', '1990-01-15', '9123-4567')

    letter = contact.update('j', 'john_doe', 'Jane Doe', 'jane@example.com', '1991-02-02', '9000-1111')

    assert_equal 'j', letter
    assert File.exist?(File.join(TEST_CONTACTS_DIR, 'j', 'jane_doe.xml'))
    refute File.exist?(File.join(TEST_CONTACTS_DIR, 'j', 'john_doe.xml'))
  end

  def test_update_across_letters_moves_the_file
    contact = Contact.new
    contact.save('Adam Smith', 'a@example.com', '1990-01-01', '1')

    letter = contact.update('a', 'adam_smith', 'Zack Smith', 'z@example.com', '1990-01-01', '1')

    assert_equal 'z', letter
    assert File.exist?(File.join(TEST_CONTACTS_DIR, 'z', 'zack_smith.xml'))
    refute File.exist?(File.join(TEST_CONTACTS_DIR, 'a', 'adam_smith.xml'))
  end

  def test_update_keeps_original_when_new_attributes_are_invalid
    contact = Contact.new
    contact.save('John Doe', 'john@example.com', '1990-01-15', '9123-4567')

    assert_raises(ArgumentError) do
      contact.update('j', 'john_doe', '  ', 'jane@example.com', '1991-02-02', '9000-1111')
    end

    doc = contact.find('j', 'john_doe')
    assert_equal 'John Doe', doc.at_xpath('//name').text
  end

  def test_drop_file_removes_existing_file_and_reports_status
    contact = Contact.new
    contact.save('John Doe', 'john@example.com', '1990-01-15', '9123-4567')

    assert contact.drop_file('j', 'john_doe')
    refute File.exist?(File.join(TEST_CONTACTS_DIR, 'j', 'john_doe.xml'))
    refute contact.drop_file('j', 'john_doe')
  end

  def test_path_traversal_is_rejected
    contact = Contact.new

    assert_raises(ArgumentError) { contact.find_all('..') }
    assert_raises(ArgumentError) { contact.find_all('a/b') }
    assert_raises(ArgumentError) { contact.find('..', 'x') }
    assert_raises(ArgumentError) { contact.find('a', '../../etc/passwd') }
    assert_raises(ArgumentError) { contact.drop_file('..', 'x') }
    assert_raises(ArgumentError) { contact.drop_file('a', '../b/y') }
  end

  def test_storage_root_is_configurable
    assert_equal TEST_CONTACTS_DIR, Contact.storage_root
  end
end
