# frozen_string_literal: true

require 'minitest/autorun'
require 'tmpdir'
require 'fileutils'

# Isolate the suite: all contact files land in a temp directory that is
# removed after the run, never in the real contacts/ tree.
TEST_CONTACTS_DIR = Dir.mktmpdir('easy-phonebook-test')

ENV['RACK_ENV'] = 'test'
ENV['CONTACTS_DIR'] = TEST_CONTACTS_DIR
ENV['SESSION_SECRET'] = 'test-only-secret-not-for-production-use-a-long-random-value-0123456789'

require_relative '../models/contact'
require_relative '../helpers/contacts_helper'

Minitest.after_run do
  FileUtils.remove_entry(TEST_CONTACTS_DIR)
end

# Wipes the temp storage before each test so tests never see each other.
module StorageIsolation
  def setup
    super
    FileUtils.rm_rf(Dir.glob(File.join(TEST_CONTACTS_DIR, '*')))
  end
end
