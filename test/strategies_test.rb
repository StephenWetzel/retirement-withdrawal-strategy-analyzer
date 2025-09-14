# frozen_string_literal: true

require_relative 'test_helper'
require_relative "../classes"

# rubocop:disable Style/NumericLiterals

# Test the Strategy class
class TestStrategy < Minitest::Test
  def setup
    accumulation_strategy_json = '{"description":"Contributing 24k per year","years":[{"strategy_name":"accumulation","contribution_amount":300,"additional_income":0,"additional_spend":0}]}'
    @accumulation_strategy = Strategy.new(json: accumulation_strategy_json, options: { years_to_simulate: 30, age_at_start: 60 }, life_expectancy: nil, strategy_num: 1)
    @wealth_basic = Wealth.new(stocks: 1000, bonds: 1000, cash: 1000)
  end

  def test_withdrawal_actually_deposits
    assert_equal 300, @accumulation_strategy.get_year(1).withdrawal(@wealth_basic, nil, nil, nil)
    assert_equal 3300, @wealth_basic.total.dollars
  end

  def test_withdrawal_actually_deposits_multiple_years
    assert_equal 300, @accumulation_strategy.get_year(1).withdrawal(@wealth_basic, nil, nil, nil)
    assert_equal 300, @accumulation_strategy.get_year(2).withdrawal(@wealth_basic, nil, nil, nil)
    assert_equal 3600, @wealth_basic.total.dollars
  end

  # TODO: get_year
  # TODO: find_strategy_hash
  # TODO: strategy_name_hashes
  # TODO: display_strategy_names
  # TODO: determine_simulation_year_options
  # TODO: simulate_years
  # TODO: get_strategy_class
  # TODO: convert_years
end

# TODO: YearStrategy.get_arg_value
# TODO: check_withdrawal_request

# Test the Accumulation class
class TestAccumulation < Minitest::Test
  attr_reader :accumulation_strategy_year_300, :accumulation_strategy_year_15673, :wealth_basic

  def setup
    @accumulation_strategy_year_300 = Accumulation.new(year_hash: JSON.parse('{"strategy_name":"accumulation","contribution_amount":300,"additional_income":0,"additional_spend":0}', symbolize_names: true), year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {})
    @accumulation_strategy_year_15673 = Accumulation.new(year_hash: JSON.parse('{"strategy_name":"accumulation","contribution_amount":15673,"additional_income":0,"additional_spend":0}', symbolize_names: true), year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {})
    @wealth_basic = Wealth.new(stocks: 1000, bonds: 1000, cash: 1000)
  end

  def test_withdrawal_actually_deposits
    assert_equal 3000, wealth_basic.total.dollars
    assert_equal 300, accumulation_strategy_year_300.withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 3300, wealth_basic.total.dollars
    assert_equal 15673, accumulation_strategy_year_15673.withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 18973, wealth_basic.total.dollars
  end

  def test_a_variety_of_withdrawal_amounts
    assert_equal 3000, wealth_basic.total.dollars
    assert_equal 0.01, Accumulation.new(year_hash: { strategy_name: "accumulation", contribution_amount: 0.01 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 3000.01, wealth_basic.total.dollars
    assert_equal 1, Accumulation.new(year_hash: { strategy_name: "accumulation", contribution_amount: 1 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 3001.01, wealth_basic.total.dollars
    assert_equal 0, Accumulation.new(year_hash: { strategy_name: "accumulation", contribution_amount: -1 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 3001.01, wealth_basic.total.dollars
    assert_equal 9498362846378, Accumulation.new(year_hash: { strategy_name: "accumulation", contribution_amount: 9498362846378 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 9498362849379.01, wealth_basic.total.dollars
  end
end

# Test the ConstantDollar class
class TestConstantDollar < Minitest::Test
  attr_reader :wealth_basic

  def setup
    @wealth_basic = Wealth.new(stocks: 1000, bonds: 1000, cash: 1000)
  end

  def test_a_variety_of_withdrawal_amounts
    assert_equal 3000, wealth_basic.total.dollars
    assert_equal 0.01, ConstantDollar.new(year_hash: { strategy_name: "constant_dollar", amount_to_withdrawal: 0.01 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 2999.99, wealth_basic.total.dollars
    assert_equal 1, ConstantDollar.new(year_hash: { strategy_name: "constant_dollar", amount_to_withdrawal: 1 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 2998.99, wealth_basic.total.dollars
    assert_equal 0, ConstantDollar.new(year_hash: { strategy_name: "constant_dollar", amount_to_withdrawal: -1 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 2998.99, wealth_basic.total.dollars
    assert_equal 2998.98, ConstantDollar.new(year_hash: { strategy_name: "constant_dollar", amount_to_withdrawal: 2998.98 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 0.01, wealth_basic.total.dollars
    assert_equal 0.01, ConstantDollar.new(year_hash: { strategy_name: "constant_dollar", amount_to_withdrawal: 5000000 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 0, wealth_basic.total.dollars
    assert_equal 0, ConstantDollar.new(year_hash: { strategy_name: "constant_dollar", amount_to_withdrawal: 5000000 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 0, wealth_basic.total.dollars
  end
end

# Test the ConstantPercentage class
class TestConstantPercentage < Minitest::Test
  attr_reader :wealth_basic

  def setup
    @wealth_basic = Wealth.new(stocks: 1000, bonds: 1000, cash: 1000)
  end

  def test_a_variety_of_withdrawal_amounts
    assert_equal 3000, wealth_basic.total.dollars
    assert_equal 120, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.04 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 2880, wealth_basic.total.dollars
    assert_equal 0, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: -0.04 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 2880, wealth_basic.total.dollars
    assert_equal 0.29, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.0001 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 2879.71, wealth_basic.total.dollars
    assert_equal 115.19, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.04 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 2764.52, wealth_basic.total.dollars
    assert_equal 110.58, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.04 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 2653.94, wealth_basic.total.dollars
    assert_equal 106.16, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.04 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 2547.78, wealth_basic.total.dollars
    assert_equal 952.51, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.37386 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 1595.27, wealth_basic.total.dollars
    assert_equal 1435.74, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.90 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 159.53, wealth_basic.total.dollars
    assert_equal 159.53, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 2.00 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 0, wealth_basic.total.dollars
    assert_equal 0, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 2.00 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 0, wealth_basic.total.dollars
  end

  def test_min_and_max_withdrawal
    assert_equal 3000, wealth_basic.total.dollars
    assert_equal 120, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.04, min_withdrawal: 100, max_withdrawal: 500 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 2880, wealth_basic.total.dollars
    assert_equal 100, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.001, min_withdrawal: 100, max_withdrawal: 500 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 2780, wealth_basic.total.dollars
    assert_equal 500, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.50, min_withdrawal: 100, max_withdrawal: 500 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 2280, wealth_basic.total.dollars
    assert_equal 1000, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.001, min_withdrawal: 1000, max_withdrawal: 5000 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 1280, wealth_basic.total.dollars
    assert_equal 1000, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.001, min_withdrawal: 1000, max_withdrawal: 5000 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 280, wealth_basic.total.dollars
    assert_equal 280, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.001, min_withdrawal: 1000, max_withdrawal: 5000 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 0, wealth_basic.total.dollars
    assert_equal 0, ConstantPercentage.new(year_hash: { strategy_name: "constant_percentage", withdrawal_percentage: 0.001, min_withdrawal: 1000, max_withdrawal: 5000 }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).withdrawal(wealth_basic, nil, nil, nil)
    assert_equal 0, wealth_basic.total.dollars
  end
end

class TestVariablePercentageWithdrawal < Minitest::Test
  attr_reader :wealth_basic, :wealth_stocks_bonds_50_50, :wealth_stocks_bonds_100_0, :wealth_stocks_bonds_0_100, :wealth_messy_distrubution

  def setup
    @wealth_basic = Wealth.new(stocks: 1000, bonds: 1000, cash: 1000)
    @wealth_stocks_bonds_50_50 = Wealth.new(stocks: 1000, bonds: 1000, cash: 0)
    @wealth_stocks_bonds_100_0 = Wealth.new(stocks: 1000, bonds: 0, cash: 0)
    @wealth_stocks_bonds_0_100 = Wealth.new(stocks: 0, bonds: 1000, cash: 0)
    @wealth_messy_distrubution = Wealth.new(total: 987654321, allocation: [13.27, 86.73, 0])
  end

  def test_pmt
    test_variables = [
      { r: 0.0376, n: 60, pmt: 0.04067946 },
      { r: 0.0376, n: 35, pmt: 0.04996608 },
      { r: 0.0469, n: 35, pmt: 0.05607271 },
      { r: 0.0345, n: 80, pmt: 0.03571779 },
      { r: 0.0345, n: 10, pmt: 0.11593865 }
    ]
    test_variables.each do |test_variable|
      assert_equal test_variable[:pmt], VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).pmt(test_variable[:r], test_variable[:n]).round(8)
    end
  end

  def test_find_rate
    assert_equal 0.0345, VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 1, age: 60, years_remaining: 30, life_expectancy: nil, options: {}).find_rate(wealth_stocks_bonds_50_50)
  end

  # TODO: remaining_years
  # TODO: Tests with some cash

  def test_find_withdrawal_percentage
    assert_equal 0.04545909, VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 1, age: 60, years_remaining: 39, life_expectancy: nil, options: {}).find_withdrawal_percentage(wealth_stocks_bonds_50_50).round(8)
    assert_equal 0.04799125, VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 5, age: 60, years_remaining: 35, life_expectancy: nil, options: {}).find_withdrawal_percentage(wealth_stocks_bonds_50_50).round(8)
    assert_equal 0.07610550, VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 23, age: 60, years_remaining: 17, life_expectancy: nil, options: {}).find_withdrawal_percentage(wealth_stocks_bonds_50_50).round(8)
    assert_equal 0.04864973, VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 1, age: 60, years_remaining: 79, life_expectancy: nil, options: {}).find_withdrawal_percentage(wealth_stocks_bonds_100_0).round(8)
    assert_equal 0.14735411, VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 72, age: 60, years_remaining: 8, life_expectancy: nil, options: {}).find_withdrawal_percentage(wealth_stocks_bonds_100_0).round(8)
    assert_equal 0.03353769, VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 31, age: 60, years_remaining: 49, life_expectancy: nil, options: {}).find_withdrawal_percentage(wealth_messy_distrubution).round(8)
  end

  def test_withdrawal
    wealth = Wealth.new(stocks: 1000, bonds: 0, cash: 0)
    assert_equal 123.34, VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 0, age: 60, years_remaining: 10, life_expectancy: nil, options: {}).withdrawal(wealth, nil, nil, nil).round(8)
    wealth = Wealth.new(stocks: 799.21, bonds: 0, cash: 0)
    assert_equal 107.09, VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 1, age: 60, years_remaining: 9, life_expectancy: nil, options: {}).withdrawal(wealth, nil, nil, nil).round(8)
    wealth = Wealth.new(stocks: 153.67, bonds: 0, cash: 0)
    assert_equal 78.71, VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 8, age: 60, years_remaining: 2, life_expectancy: nil, options: {}).withdrawal(wealth, nil, nil, nil).round(8)

    wealth = Wealth.new(total: 1000, allocation: [70, 30, 0])
    assert_equal 118.88, VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 0, age: 60, years_remaining: 10, life_expectancy: nil, options: {}).withdrawal(wealth, nil, nil, nil).round(8)
    wealth = Wealth.new(total: 865.68, allocation: [70, 30, 0])
    assert_equal 112.23, VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 1, age: 60, years_remaining: 9, life_expectancy: nil, options: {}).withdrawal(wealth, nil, nil, nil).round(8)
    wealth = Wealth.new(total: 187.17, allocation: [70, 30, 0])
    assert_equal 95.45, VariablePercentageWithdrawal.new(year_hash: { strategy_name: 'variable_percentage_withdrawal' }, year_num: 8, age: 60, years_remaining: 2, life_expectancy: nil, options: {}).withdrawal(wealth, nil, nil, nil).round(8)
  end
end

# TODO: Results
# TODO: Result


# rubocop:enable Style/NumericLiterals
