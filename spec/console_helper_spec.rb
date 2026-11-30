# frozen_string_literal: true

require 'spec_helper'
require_relative '../app/console_helper'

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

  let(:f_table) do
    [
      '67',
      %w[1 2 3],
      [%w[one two three]]
    ]
  end

  it 'render table' do
    table = render_table(*f_table)

    expect(table).to be_a(Terminal::Table)
    expect(table.title).to eq('67')
    expect(table.to_s).to include('1', '2', '3', 'one', 'two', 'three')
  end
end
