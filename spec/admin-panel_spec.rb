# frozen_string_literal: true

require 'spec_helper'
require_relative '../app/require'

RSpec.describe 'AdminPanel' do
  describe '#print_admin_menu' do
    it 'prints greeting and menu body' do
      expect(self).to receive(:puts_from_I18n).with('admin.main_menu.greeting', { name: 'Admin' })
      expect(self).to receive(:puts_from_I18n).with('admin.main_menu.body')

      print_admin_menu({ 'name' => 'Admin' })
    end
  end

  describe '#print_status_overall_menu' do
    it 'prints status menu body' do
      expect(self).to receive(:puts_from_I18n).with('admin.status_menu.body')

      print_status_overall_menu
    end
  end

  describe '#run_admin_panel' do
    it 'shows orders list when action is 1' do
      allow(self).to receive(:print_admin_menu)
      allow(self).to receive(:gets).and_return("1\n")
      expect(self).to receive(:clear_console)
      expect(self).to receive(:show_orders_list)

      run_admin_panel({ 'name' => 'Admin' })
    end

    it 'loops status menu until :back when action is 2' do
      allow(self).to receive(:print_admin_menu)
      allow(self).to receive(:gets).and_return("2\n")
      expect(self).to receive(:clear_console)
      expect(self).to receive(:run_status_overall_work).and_return(nil, MOVE_TO_PREV_PANEL)

      run_admin_panel({ 'name' => 'Admin' })
    end

    it 'returns :back when action is 3' do
      allow(self).to receive(:print_admin_menu)
      allow(self).to receive(:gets).and_return("3\n")
      expect(self).to receive(:clear_console)
      expect(self).to receive(:puts_from_I18n).with('admin.main_menu.leaving')

      expect(run_admin_panel({ 'name' => 'Admin' })).to eq(MOVE_TO_PREV_PANEL)
    end

    it 'returns nil on unknown action' do
      allow(self).to receive(:print_admin_menu)
      allow(self).to receive(:gets).and_return("99\n")

      expect(run_admin_panel({ 'name' => 'Admin' })).to be_nil
    end
  end

  describe '#run_status_overall_work' do
    it 'shows statuses when action is 1' do
      allow(self).to receive(:print_status_overall_menu)
      allow(self).to receive(:puts)
      allow(self).to receive(:gets).and_return("1\n")
      expect(self).to receive(:clear_console)
      expect(self).to receive(:status_show)

      run_status_overall_work
    end

    it 'changes status when action is 2' do
      allow(self).to receive(:print_status_overall_menu)
      allow(self).to receive(:puts)
      allow(self).to receive(:gets).and_return("2\n")
      expect(self).to receive(:run_change_status_work)

      run_status_overall_work
    end

    it 'returns :back when action is 3' do
      allow(self).to receive(:print_status_overall_menu)
      allow(self).to receive(:puts)
      allow(self).to receive(:gets).and_return("3\n")
      expect(self).to receive(:clear_console)
      expect(self).to receive(:puts_from_I18n).with('admin.status_menu.returning')

      expect(run_status_overall_work).to eq(MOVE_TO_PREV_PANEL)
    end

    it 'returns nil on unknown action' do
      allow(self).to receive(:print_status_overall_menu)
      allow(self).to receive(:puts)
      allow(self).to receive(:gets).and_return("0\n")

      expect(run_status_overall_work).to be_nil
    end
  end

  describe '#status_show' do
    it 'prints short table when orders exist' do
      orders = [{ 'id' => 1, 'final_price' => 500, 'status' => 'new' }]
      allow(I18n).to receive(:t).and_return('text')
      allow(self).to receive(:load_data).with(ORDERS_DB_FILE).and_return(orders)
      expect(self).to receive(:table_puts)

      status_show
    end

    it 'prints empty message when no orders' do
      allow(self).to receive(:load_data).with(ORDERS_DB_FILE).and_return([])
      expect(self).to receive(:puts_from_I18n).with('admin.orders.empty')

      status_show
    end
  end

  describe '#show_orders_list' do
    it 'prints full table when orders exist' do
      orders = [{
        'id' => 1, 'user_id' => 2, 'color' => 'red',
        'size' => 'M', 'quantity' => 1, 'final_price' => 500, 'status' => 'new'
      }]
      allow(I18n).to receive(:t).and_return('text')
      allow(self).to receive(:load_data).with(ORDERS_DB_FILE).and_return(orders)
      expect(self).to receive(:table_puts)

      show_orders_list
    end

    it 'prints empty message when no orders' do
      allow(self).to receive(:load_data).with(ORDERS_DB_FILE).and_return([])
      expect(self).to receive(:puts_from_I18n).with('admin.orders.empty')

      show_orders_list
    end
  end

  describe '#status_change' do
    it 'updates status from new to printing' do
      order = { 'id' => 1, 'status' => 'new' }
      allow(I18n).to receive(:t).and_return('text')
      allow(self).to receive(:puts_from_I18n)
      expect(self).to receive(:update_order_status).with([order], order, 'printing')

      status_change([order], order)
    end

    it 'updates status from printing to ready' do
      order = { 'id' => 1, 'status' => 'printing' }
      allow(I18n).to receive(:t).and_return('text')
      allow(self).to receive(:puts_from_I18n)
      expect(self).to receive(:update_order_status).with([order], order, 'ready')

      status_change([order], order)
    end

    it 'prints no_actions for ready status' do
      order = { 'id' => 1, 'status' => 'ready' }
      allow(I18n).to receive(:t).and_return('text')
      allow(self).to receive(:puts_from_I18n)
      expect(self).to receive(:puts_from_I18n).with('admin.change_status.no_actions', anything)

      status_change([order], order)
    end
  end

  describe '#run_change_status_work' do
    it 'changes status when order is found' do
      order = { 'id' => 1, 'status' => 'new' }
      allow(self).to receive(:puts_from_I18n)
      allow(self).to receive(:gets).and_return("1\n")
      allow(self).to receive(:load_data).with(ORDERS_DB_FILE).and_return([order])
      allow(self).to receive(:find_order_by_id).with([order], '1').and_return(order)
      expect(self).to receive(:clear_console)
      expect(self).to receive(:status_change).with([order], order)

      run_change_status_work
    end

    it 'prints not found when order is missing' do
      orders = [{ 'id' => 1, 'status' => 'new' }]
      allow(self).to receive(:puts_from_I18n)
      allow(self).to receive(:gets).and_return("99\n")
      allow(self).to receive(:load_data).with(ORDERS_DB_FILE).and_return(orders)
      allow(self).to receive(:find_order_by_id).with(orders, '99').and_return(nil)
      expect(self).to receive(:puts_from_I18n).with('admin.change_status.order_not_found')

      run_change_status_work
    end

    it 'prints empty message when orders are empty' do
      allow(self).to receive(:puts_from_I18n)
      allow(self).to receive(:gets).and_return("1\n")
      allow(self).to receive(:load_data).with(ORDERS_DB_FILE).and_return([])
      expect(self).to receive(:puts_from_I18n).with('admin.orders.empty')

      run_change_status_work
    end
  end
end
