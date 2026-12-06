# frozen_string_literal: true

require 'spec_helper'
require_relative '../app/require'

RSpec.describe 'Database' do
  it 'authentificate user' do
    expect(authenticate_user('67')).to eq({"id" => 4, "name" => "67", "password_digest" => "$2a$12$URPGLp9gykcx0OlFVwl2cOE6FfEGVtdBZytOkf608sud.Rih5UAu2", "phone" => "67", "role" => "admin"})
  end

# def password_correct?(user, password)
#   hash_from_db = user.nil? ? nil : user['password_digest']
#   return false if hash_from_db.nil?
#   verify_password(hash_from_db, password)
# end

  it 'check if password is correct' do
    user = authenticate_user('67')

    password = '67'

    expect(password_correct?(user, password)).to be true
  end

  it 'check if password is not correct' do
    user = authenticate_user('67')

    password = '69'

    expect(password_correct?(user, password)).to be false
  end

  # def log_in
  #   phone = ask_promt('auth.login.prompt_phone')
  #   password = ask_promt('auth.login.prompt_password')
  #   user = authenticate_user(phone)
  #   return nil if user.nil?
  #   return user if password_correct?(user, password)
  #   nil
  # end

  it 'logs in user with valid data' do
    allow(self).to receive(:ask_promt).and_return('67', '67')

    user = log_in

    expect(user).not_to be_nil
  end

  it 'returns nil when password is wrong' do
    allow(self).to receive(:ask_promt).and_return('67', 'wrong_password')

    expect(log_in).to be_nil
  end

  it 'returns nil when user is not found' do
    allow(self).to receive(:ask_promt).and_return('non_existent_phone', '67')

    expect(log_in).to be_nil
  end

  it 'returns false when user is nil or has no password_digest' do
    expect(password_correct?(nil, '67')).to be false
    expect(password_correct?({}, '67')).to be false
  end
end
