# frozen_string_literal: true

require 'spec_helper'
require_relative '../app/render'
require_relative '../app/require'

RSpec.describe 'Render /' do
  it 'puts_from_I18n' do
    allow(I18n).to receive(:t).with('text').and_return('Yo!')

    expect {puts_from_I18n('text')}.to output("Yo!\n").to_stdout
  end

  it 'print_from_I18n' do
    allow(I18n).to receive(:t).with('text').and_return('Yo!')

    expect {print_from_I18n('text')}.to output("Yo!").to_stdout
  end

  it 'table puts' do
      allow(self).to receive(:render_table).with('My Table', ['ID', 'Name'], [['1', 'Alice']]).and_return("+----+-------+\n| ID | Name  |\n+----+-------+")

      expected_output = "+----+-------+\n| ID | Name  |\n+----+-------+\n"

      expect { 
        table_puts('My Table', ['ID', 'Name'], [['1', 'Alice']]) 
      }.to output(expected_output).to_stdout
    end
end
