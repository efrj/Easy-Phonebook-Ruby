# frozen_string_literal: true

require 'sinatra'
require 'sinatra/flash'
require_relative 'models/contact'
require_relative 'helpers/contacts_helper'

# rack-session requires a secret of at least 64 characters.
set :session_secret, ENV.fetch('SESSION_SECRET',
                               'development-only-secret-change-me-in-production-use-a-long-random-value-0123456789')
enable :sessions

configure :test do
  # Rack::Test sends Host: example.org; allow any host in the test env.
  # (No-op on Sinatra versions without host authorization.)
  set :host_authorization, permitted_hosts: []
end

get '/' do
  erb :index
end

get '/contact/new' do
  erb :new
end

post '/contact/save' do
  contact = Contact.new
  attributes = [params[:contact_name], params[:contact_email],
                params[:contact_birthdate], params[:contact_phone_number]]

  letter =
    if params[:letter_contact] && params[:xml_file]
      contact.update(params[:letter_contact], params[:xml_file], *attributes)
    else
      contact.save(*attributes)
    end

  flash[:notice] = 'The contact was saved successfully.'
  redirect "/letter/#{letter}"
rescue ArgumentError => e
  flash[:error] = "Could not save the contact: #{e.message}."
  redirect back
end

get '/letter/:letter' do
  @letter = params[:letter].to_s.downcase
  halt 404 unless @letter.match?(Contact::LETTER_PATTERN)

  @files = Contact.new.find_all(@letter)
  erb :list
end

get '/contact/show/:letter/:file' do
  @letter_contact = params[:letter]
  @xml_file = params[:file]
  @file = Contact.new.find(@letter_contact, @xml_file)
  halt 404 if @file.nil?

  erb :show, layout: false
rescue ArgumentError
  halt 404
end

post '/contact/delete/:letter/:file' do
  Contact.new.drop_file(params[:letter], params[:file])
  flash[:notice] = 'The contact was deleted successfully.'
  redirect "/letter/#{params[:letter]}"
rescue ArgumentError
  halt 404
end

not_found do
  status 404
  erb :not_found
end
