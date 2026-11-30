# frozen_string_literal: true

SIZE_COEFFICIENTS = { 's' => 1.0, 'm' => 1.5, 'l' => 2.0 }.freeze

def run_store_menu(logged_user, cart = [])
  clear_console
  username = logged_user.is_a?(Hash) ? (logged_user['name'] || logged_user[:name]) : logged_user

  puts_from_I18n_additional('user.store_menu.greeting', { username: username })
  puts_from_I18n_additional('user.store_menu.body', { count: cart.size })
  print_from_I18n('user.store_menu.prompt')

  choice = gets.chomp
  get_store_action(choice, logged_user, cart)
end

def get_store_action(action, logged_user, cart)
  case action
  when '1'
    show_models_catalog
    run_store_menu(logged_user, cart)
  when '2'
    show_materials_catalog
    run_store_menu(logged_user, cart)
  when '3'
    updated_cart = add_to_cart(cart)
    run_store_menu(logged_user, updated_cart)
  when '4'
    updated_cart = manage_cart(cart, logged_user)
    run_store_menu(logged_user, updated_cart)
  when '5'
    clear_console
  else
    puts_from_I18n('user.store_menu.invalid_action')
    sleep(1.5)
    run_store_menu(logged_user, cart)
  end
end

def show_models_catalog
  clear_console
  models = ModelEntity.all_models

  puts_from_I18n('user.catalog.models_header')
  models.each do |m|
    puts_from_I18n_additional('user.catalog.model_item', { id: m['id'], title: m['title'], price: m['base_price'] })
  end
  puts_from_I18n('user.catalog.press_enter')
  gets
end

def show_materials_catalog
  clear_console
  materials = MaterialEntity.all_materials

  puts_from_I18n('user.catalog.materials_header')
  materials.each do |mat|
    puts_from_I18n_additional('user.catalog.material_item',
                              { id: mat['id'], name: mat['name'], price: mat['extra_price'] })
  end
  puts_from_I18n('user.catalog.press_enter')
  gets
end

def add_to_cart(cart)
  clear_console
  puts_from_I18n('user.add_to_cart.header')

  print_from_I18n('user.add_to_cart.prompt_model')
  model_input = gets.chomp
  return cart if model_input.downcase == 'back'

  selected_model = ModelEntity.find_model_by_id(model_input)
  unless selected_model
    puts_from_I18n('user.add_to_cart.model_not_found')
    sleep(1.5)
    return cart
  end

  print_from_I18n('user.add_to_cart.prompt_material')
  material_input = gets.chomp
  selected_material = MaterialEntity.find_material_by_id(material_input)
  unless selected_material
    puts_from_I18n('user.add_to_cart.material_not_found')
    sleep(1.5)
    return cart
  end

  print_from_I18n('user.add_to_cart.prompt_color')
  color_input = gets.chomp

  print_from_I18n('user.add_to_cart.prompt_size')
  size_input = gets.chomp.downcase
  unless SIZE_COEFFICIENTS.key?(size_input)
    puts_from_I18n('user.add_to_cart.prompt_size_not_found')
    return cart
  end
  size_coef = SIZE_COEFFICIENTS[size_input]

  clear_console
  puts_from_I18n_additional(
    'user.add_to_cart.summary',
    {
      model_title: selected_model['title'],
      model_price: selected_model['base_price'],
      material_name: selected_material['name'],
      material_price: selected_material['extra_price'],
      color: color_input,
      size: size_input.upcase
    }
  )
  print_from_I18n('user.add_to_cart.prompt_quantity')

  quantity_input = gets.chomp.to_i
  if quantity_input <= 0
    puts_from_I18n('user.add_to_cart.invalid_quantity')
    sleep(1.5)
    return cart
  end

  item_total = (selected_model['base_price'] * size_coef + selected_material['extra_price']) * quantity_input
  cart_item = {
    'model_id' => selected_model['id'],
    'model' => selected_model['title'],
    'material_id' => selected_material['id'],
    'material' => selected_material['name'],
    'color' => color_input,
    'size' => size_input,
    'quantity' => quantity_input,
    'total' => item_total
  }

  cart << cart_item
  puts_from_I18n('user.add_to_cart.success')
  sleep(1.5)
  cart
end

def manage_cart(cart, logged_user)
  clear_console
  if cart.empty?
    puts_from_I18n('user.cart.empty')
    puts_from_I18n('user.catalog.press_enter')
    gets
    return cart
  end

  puts_from_I18n('user.cart.header')
  total_items_count = 0
  total_sum = 0

  cart.each_with_index do |item, index|
    subtotal = item['total']
    total_sum += subtotal
    total_items_count += item['quantity']

    puts_from_I18n_additional(
      'user.cart.item_details',
      {
        index: index + 1,
        model: item['model'],
        material: item['material'],
        color: item['color'],
        size: item['size'].upcase,
        quantity: item['quantity'],
        subtotal: subtotal
      }
    )
  end

  if total_items_count >= 5
    discount_sum = total_sum * 0.1
    total_sum -= discount_sum
    puts_from_I18n_additional('user.cart.discount', { discount_sum: discount_sum.round(2) })
  end

  puts_from_I18n_additional('user.cart.total_sum', { total: total_sum.round(2) })
  puts_from_I18n('user.cart.actions')
  print_from_I18n('user.cart.prompt_action')

  action = gets.chomp
  case action
  when '1'
    OrderEntity.create_order(cart, logged_user)
    puts_from_I18n('user.cart.order_success')
    sleep(2)
    []
  when '2'
    print_from_I18n('user.cart.prompt_delete_index')
    idx = gets.chomp.to_i - 1
    if idx >= 0 && idx < cart.size
      removed = cart.delete_at(idx)
      puts_from_I18n_additional('user.cart.item_deleted', { model: removed['model'] })
    else
      puts_from_I18n('user.cart.invalid_index')
    end
    sleep(1.5)
    manage_cart(cart, logged_user)
  when '3'
    cart
  else
    puts_from_I18n('user.cart.invalid_action')
    sleep(1)
    manage_cart(cart, logged_user)
  end
end
