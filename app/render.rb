# frozen_string_literal: true

def puts_from_I18n(text)
  puts I18n.t(text)
end

def print_from_I18n(text)
  print I18n.t(text)
end

def puts_from_I18n_additional(text, data = {})
  puts I18n.t(text) % data
end

def print_from_I18n_additional(text, data)
  print I18n.t(text, data)
end

def table_puts(title, headings, rows)
  puts render_table(title, headings, rows)
end
