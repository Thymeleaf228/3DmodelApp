# frozen_string_literal: true

require 'spec_helper'
require_relative '../../app/entities/user'
require_relative '../../app/require'

RSpec.describe 'User entity helpers' do
  describe '#create_user' do
    it '' do

    end
  end

  describe '#load_users' do
    let(:f_users) do
    [
      { 'name' => 'Ivan', 'phone' => '123456789', 'role' => USER_ROLES[:user] },
      { 'name' => 'Admin', 'phone' => '987654321', 'role' => USER_ROLES[:admin] }
    ]
  end

  it 'повертає масив користувачів з YAML-файлу' do
    allow(YAML).to receive(:load_file).and_return(f_users)

    users = load_users

    expect(users).to eq(f_users)
  end
  end
end
