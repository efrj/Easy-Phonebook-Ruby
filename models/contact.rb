# frozen_string_literal: true

require 'nokogiri'
require 'fileutils'

# Contact persists phonebook entries as individual XML files, grouped in
# directories named after the first letter of the contact name:
#
#   contacts/letters/<letter>/<normalized_name>.xml
#
# The storage root can be overridden with the CONTACTS_DIR environment
# variable, which is how the test suite isolates itself from real data.
class Contact
  LETTER_PATTERN = /\A[[:alpha:]]\z/
  FILE_PATTERN = /\A[a-z0-9_-]+\z/

  class << self
    attr_writer :storage_root

    def storage_root
      @storage_root ||= ENV.fetch('CONTACTS_DIR', 'contacts/letters')
    end
  end

  attr_reader :name, :email, :birthdate, :phone_number

  # Returns the XML files stored under +letter+, sorted by file name.
  # Raises ArgumentError when +letter+ is not a single alphabetic character.
  def find_all(letter)
    letter = normalize_letter(letter)
    Dir.glob(File.join(self.class.storage_root, letter, '*.xml')).sort
  end

  # Finds a single contact and returns it as a Nokogiri document, or nil
  # when the file does not exist. Raises ArgumentError on invalid input.
  def find(letter, file)
    letter = normalize_letter(letter)
    file = normalize_file(file)
    path = File.join(self.class.storage_root, letter, "#{file}.xml")
    return nil unless File.exist?(path)

    Nokogiri::XML(File.open(path))
  end

  # Persists a contact and returns the letter directory it was stored in.
  # Raises ArgumentError when any attribute is blank or the name does not
  # start with an alphabetic character.
  def save(name, email, birthdate, phone_number)
    validate_presence!(name: name, email: email, birthdate: birthdate, phone_number: phone_number)

    @name = name.strip
    @email = email.strip
    @birthdate = birthdate.strip
    @phone_number = phone_number.strip

    letter = normalize_letter(@name[0])
    file_name = normalize_file(@name)

    builder = Nokogiri::XML::Builder.new do |xml|
      xml.contact do
        xml.name @name
        xml.email @email
        xml.birthdate @birthdate
        xml.phone_number @phone_number
      end
    end

    directory = File.join(self.class.storage_root, letter)
    FileUtils.mkdir_p(directory)
    File.write(File.join(directory, "#{file_name}.xml"), builder.to_xml)

    letter
  end

  # Replaces an existing contact with new attributes. The new contact is
  # saved first so invalid input never deletes the original, then the old
  # file is removed unless the edit kept the same name. Returns the letter
  # directory the contact was stored in.
  def update(old_letter, old_file, name, email, birthdate, phone_number)
    old_letter = normalize_letter(old_letter)
    old_file = normalize_file(old_file)

    new_letter = save(name, email, birthdate, phone_number)

    old_path = File.join(self.class.storage_root, old_letter, "#{old_file}.xml")
    new_path = File.join(self.class.storage_root, new_letter, "#{normalize_file(@name)}.xml")
    File.delete(old_path) if old_path != new_path && File.exist?(old_path)

    new_letter
  end

  # Deletes a contact file. Returns true when a file was removed, false
  # when there was nothing to delete. Raises ArgumentError on invalid input.
  def drop_file(letter, file)
    letter = normalize_letter(letter)
    file = normalize_file(file)
    path = File.join(self.class.storage_root, letter, "#{file}.xml")
    return false unless File.exist?(path)

    File.delete(path)
    true
  end

  private

  # Accepts a single alphabetic character (downcased). Anything else —
  # including path separators — is rejected to prevent directory traversal.
  def normalize_letter(letter)
    normalized = letter.to_s.strip.downcase
    raise ArgumentError, "invalid letter: #{letter.inspect}" unless normalized.match?(LETTER_PATTERN)

    normalized
  end

  # Normalizes a contact name into a safe file name: spaces become
  # underscores and anything outside [a-z0-9_-] is removed, so the result
  # can never escape the letter directory. Inputs carrying path separators,
  # parent-directory markers or null bytes are rejected outright instead
  # of being silently remapped.
  def normalize_file(name)
    raw = name.to_s.strip
    if raw.match?(%r{[\\/]}) || raw.include?('..') || raw.include?("\0")
      raise ArgumentError, "invalid file name: #{name.inspect}"
    end

    normalized = raw.downcase.gsub(/\s+/, '_').gsub(/[^a-z0-9_-]/, '')
    raise ArgumentError, "invalid file name: #{name.inspect}" unless normalized.match?(FILE_PATTERN)

    normalized
  end

  def validate_presence!(attributes)
    attributes.each do |key, value|
      raise ArgumentError, "#{key} must not be blank" if value.to_s.strip.empty?
    end
  end
end
