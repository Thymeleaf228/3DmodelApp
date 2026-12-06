# frozen_string_literal: true

require 'spec_helper'
require_relative '../app/require'

RSpec.describe 'Database' do
  it 'verify password' do
    expect(verify_password('$2a$12$5KMW7RaxKom9i2AND/bTX.tqMn4OciypEFhdr0WK0LSgaXJNRncxq', 'secret123')).to be(true)
  end

  it 'creates the next ID when users exist' do
    users = [{ 'id' => '1' }, { 'id' => '2' }, { 'id' => '5' }]

    expect(create_next_id(users)).to eq(6)
  end

  it 'creates the next ID when users list is empty' do
    users = []

    expect(create_next_id(users)).to eq(1)
  end
end
