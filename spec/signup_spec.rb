# frozen_string_literal: true

require 'spec_helper'
require_relative '../app/require'

RSpec.describe 'Signup' do
  describe '#sign_up' do
    it 'prints phone_exists when user with this phone already exists' do
      allow(self).to receive(:clear_console)
      allow(self).to receive(:ask_promt).and_return('Sviat', '67', '1234')
      allow(self).to receive(:load_users).and_return([{ 'phone' => '67' }])

      expect(self).to receive(:puts_from_I18n).with('auth.signup.phone_exists', { phone: '67' })
      expect(self).not_to receive(:create_user)

      sign_up
    end

    it 'creates a new user when phone is not taken' do
      allow(self).to receive(:clear_console)
      allow(self).to receive(:ask_promt).and_return('Sviat', '999', '1234')
      allow(self).to receive(:load_users).and_return([{ 'phone' => '67' }])

      expect(self).to receive(:puts_from_I18n).with('auth.signup.registering')
      expect(self).to receive(:create_user).with('Sviat', '999', '1234')
      expect(self).to receive(:puts_from_I18n).with('auth.signup.success', { name: 'Sviat' })

      sign_up
    end
  end
end
