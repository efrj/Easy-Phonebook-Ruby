# frozen_string_literal: true

# Generates 50 sample contacts with random names, emails, birthdates and
# phone numbers. Run it from the project root with:
#
#   bundle exec ruby seed.rb
#
# Faces no dependency on the current working directory besides the default
# contacts storage; set CONTACTS_DIR to seed another location.

require_relative 'models/contact'

NAMES = %w[
  Ronald Peter Adam Shaquile Keanu Rocky Oliver Jake Noah James Jack Connor
  Donald Liam John Harry Callum Mason Robert Jacob Michael Charlie Kyle
  William Thomas Joe Ethan David George Reece Richard Oscar Rhys Alexander
  Joseph Charles Damian Daniel Amelia Margaret Jameson Michely Mickey Emma
  Mary Samantha Olivia Patricia Isla Bethany Sophia Jennifer Emily Elizabeth
  Isabella Donna Poppy Joanne Ava Linda Megan Mia Barbara Victoria Susan
  Jessica Lauren Abigail Lily Michelle Madison Mariah Sophie Tracy Charlotte
  Sarah Vada Dana Serena Zyon Zion Zachary Zac Xeno Yngo Travis Victor
  Lando Walter Cristopher
].freeze

SURNAMES = [
  'Nelson', 'Parker', 'Silverstone', 'Jameson', 'Jackson', 'Dickson',
  'Smith', 'Murphy', 'Li', "O'Kelly", 'Johnson', 'Jones', 'Wilson',
  "O'Sullivan", 'Williams', 'Lam', 'Brown', 'Walsh', 'Martin', 'Taylor',
  'Gelbero', 'Davies', "O'Brien", 'Miller', 'Roy', 'Byrne', 'Davis',
  'Tremblay', 'Morton', 'Singh', 'Evans', "O'Ryan", 'Garcia', 'Lee', 'White',
  'Wang', 'Thomas', "O'Connor", 'Rodriguez', 'Gagnon', 'Roberts', "O'Neill",
  'Anderson', 'Lancaster', 'Halen', 'Richards', 'Denvers'
].freeze

TOTAL = 50

TOTAL.times do
  full_name = "#{NAMES.sample} #{SURNAMES.sample} #{SURNAMES.sample}"
  email = "#{full_name.downcase.gsub(/\s+/, '_').delete("'")}@example.com"
  birthdate = format('%<year>d-%<month>02d-%<day>02d',
                     year: rand(1940..2005), month: rand(1..12), day: rand(1..28))
  phone = format('9%d%d%d-%d%d%d%d', rand(0..9), rand(0..9), rand(0..9),
                 rand(0..9), rand(0..9), rand(0..9), rand(0..9))

  Contact.new.save(full_name, email, birthdate, phone)
  puts "Contact created: #{full_name}"
end

puts "Done: #{TOTAL} sample contacts created."
