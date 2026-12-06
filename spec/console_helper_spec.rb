# frozen_string_literal: true

require 'spec_helper'
require_relative '../app/require'

RSpec.describe 'Console helper /' do
  it 'clear console' do
    allow(self).to receive(:system).and_return(true)
    expect(clear_console).to be(true)
  end

  it 'puts I18n' do
    allow(self).to receive(:puts_from_I18n)
    allow(self).to receive(:gets).and_return("yes\n")
    expect(ask_promt('some text')).to eq('yes')
  end

  it 'builds a terminal table' do
    table = render_table('Users', %w[ID Name], [[1, 'Ivan'], [2, 'Olena']])

    expect(table).to be_a(Terminal::Table)
    expect(table.to_s).to include('Users', 'ID', 'Name', 'Ivan', 'Olena')
  end

end
