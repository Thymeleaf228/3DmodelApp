# frozen_string_literal: true

require 'spec_helper'
require_relative '../../app/entities/user'
require_relative '../../app/require'

RSpec.describe 'User entity helpers' do
  let(:db_path) { get_path(USERS_DB_FILE) }

  let(:f_users) do
    [
      { 'id' => 1, 'name' => 'Ivan', 'phone' => '123456789', 'role' => USER_ROLES[:user] },
      { 'id' => 2, 'name' => 'Admin', 'phone' => '987654321', 'role' => USER_ROLES[:admin] }
    ]
  end

  describe '#create_user' do
    it 'створюємо юзера' do
      allow(File).to receive(:exist?).with(db_path).and_return(true)
      allow(YAML).to receive(:load_file).with(db_path).and_return(f_users.dup)
      allow(BCrypt::Password).to receive(:create).with('secret123').and_return('hash67')

      expected_users = f_users + [
        {
          'id' => 3,
          'name' => 'Oleg',
          'phone' => '555666777',
          'password_digest' => 'hash67',
          'role' => USER_ROLES[:user]
        }
      ]

      expect(File).to receive(:write).with(db_path, expected_users.to_yaml)

      create_user('Oleg', '555666777', 'secret123')
    end
  end

  describe '#load_users' do
    it 'повертає масив користувачів з YAML-файлу' do
      allow(File).to receive(:exist?).with(db_path).and_return(true)
      allow(YAML).to receive(:load_file).with(db_path).and_return(f_users)

      users = load_users

      expect(users).to eq(f_users)
    end
  end
end
