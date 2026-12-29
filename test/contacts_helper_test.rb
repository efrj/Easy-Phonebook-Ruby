# frozen_string_literal: true

require_relative 'test_helper'
require_relative '../helpers/contacts_helper'

class ContactsHelperTest < Minitest::Test
  include ContactsHelper

  def test_contact_name_upcases_and_underscores_to_spaces
    assert_equal 'JOHN DOE', contact_name('contacts/letters/j/john_doe.xml')
  end

  def test_file_letter_returns_parent_directory_name
    assert_equal 'j', file_letter('contacts/letters/j/john_doe.xml')
  end

  def test_file_name_returns_basename_without_extension
    assert_equal 'john_doe', file_name('contacts/letters/j/john_doe.xml')
  end

  def test_helpers_work_with_arbitrary_storage_roots
    path = File.join(TEST_CONTACTS_DIR, 'm', 'mary_okelly.xml')

    assert_equal 'MARY OKELLY', contact_name(path)
    assert_equal 'm', file_letter(path)
    assert_equal 'mary_okelly', file_name(path)
  end
end
