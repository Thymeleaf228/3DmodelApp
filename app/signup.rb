# frozen_string_literal: true

def sign_up
  clear_console
  name = ask_promt('auth.signup.prompt_username')
  phone = ask_promt('auth.signup.prompt_phone')
  password = ask_promt('auth.signup.prompt_password')
  clear_console

  users = load_users
  if users.any? { |user| user['phone'] == phone }
    puts_from_I18n_additional('auth.signup.phone_exists', phone: phone)
  else
    puts_from_I18n('auth.signup.registering')
    create_user(name, phone, password)

    puts_from_I18n_additional('auth.signup.success', name: name)
  end
end
