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

  describe '#write_users' do
    it 'writes users data to the database file' do
      users = [{ 'id' => 1, 'name' => 'Alice' }]

      expect(File).to receive(:write) do |filepath, content|
        expect(filepath).to end_with('users.yml')
        expect(content).to eq(users.to_yaml)
      end

      write_users(users)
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

describe '#create_user (real file write and read)' do
    let(:test_db_name) { 'test_users' }
    let(:test_db_path) { get_path(test_db_name) }

    before do
      stub_const('USERS_DB_FILE', test_db_name)
    end

    after do
      File.delete(test_db_path) if File.exist?(test_db_path)
    end

    it 'writes the new user to the YAML file and reads it back' do
      create_user('Alice', '123456789', 'secret123')

      expect(File.exist?(test_db_path)).to be true

      saved_users = load_users
      expect(saved_users.size).to eq(1)

      created_user = saved_users.first
      expect(created_user['id']).to eq(1)
      expect(created_user['name']).to eq('Alice')
      expect(created_user['phone']).to eq('123456789')
      expect(created_user['role']).to eq(USER_ROLES[:user])
      expect(BCrypt::Password.new(created_user['password_digest'])).to eq('secret123')
    end
  end
end
