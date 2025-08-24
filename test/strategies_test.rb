# frozen_string_literal: true

require_relative 'test_helper'
require_relative "../classes"

# rubocop:disable Style/NumericLiterals

# Test the Strategy class
class TestStrategy < Minitest::Test
  def setup
    accumulation_strategy_json = '{"description":"Contributing 24k per year","years":[{"strategy":"accumulation","contribution_amount":300,"additional_income":0,"additional_spend":0}]}'
    @accumulation_strategy = Strategy.new(accumulation_strategy_json)
    @wealth_basic = Wealth.new(stocks: 1000, bonds: 1000, cash: 1000)
  end

  def test_withdrawal_actually_deposits
    assert_equal 300, @accumulation_strategy.get_year(1).withdrawal(@wealth_basic)
    assert_equal 3300, @wealth_basic.total.dollars
  end

  def test_withdrawal_actually_deposits_multiple_years
    assert_equal 300, @accumulation_strategy.get_year(1).withdrawal(@wealth_basic)
    assert_equal 300, @accumulation_strategy.get_year(2).withdrawal(@wealth_basic)
    assert_equal 3600, @wealth_basic.total.dollars
  end
end

# Test the Accumulation class
class TestAccumulation < Minitest::Test
  attr_reader :accumulation_strategy_year_300, :accumulation_strategy_year_15673, :wealth_basic

  def setup
    @accumulation_strategy_year_300 = Accumulation.new(JSON.parse('{"strategy":"accumulation","contribution_amount":300,"additional_income":0,"additional_spend":0}', symbolize_names: true), {})
    @accumulation_strategy_year_15673 = Accumulation.new(JSON.parse('{"strategy":"accumulation","contribution_amount":15673,"additional_income":0,"additional_spend":0}', symbolize_names: true), {})
    @wealth_basic = Wealth.new(stocks: 1000, bonds: 1000, cash: 1000)
  end

  def test_withdrawal_actually_deposits
    assert_equal 3000, wealth_basic.total.dollars
    assert_equal 300, accumulation_strategy_year_300.withdrawal(wealth_basic)
    assert_equal 3300, wealth_basic.total.dollars
    assert_equal 15673, accumulation_strategy_year_15673.withdrawal(wealth_basic)
    assert_equal 18973, wealth_basic.total.dollars
  end

  def test_a_variety_of_withdrawal_amounts
    assert_equal 3000, wealth_basic.total.dollars
    assert_equal 0.01, Accumulation.new({ strategy: "accumulation", contribution_amount: 0.01 }, {}).withdrawal(wealth_basic)
    assert_equal 3000.01, wealth_basic.total.dollars
    assert_equal 1, Accumulation.new({ strategy: "accumulation", contribution_amount: 1 }, {}).withdrawal(wealth_basic)
    assert_equal 3001.01, wealth_basic.total.dollars
    assert_equal 0, Accumulation.new({ strategy: "accumulation", contribution_amount: -1 }, {}).withdrawal(wealth_basic)
    assert_equal 3001.01, wealth_basic.total.dollars
    assert_equal 9498362846378, Accumulation.new({ strategy: "accumulation", contribution_amount: 9498362846378 }, {}).withdrawal(wealth_basic)
    assert_equal 9498362849379.01, wealth_basic.total.dollars
  end
end

# Test the ConstantDollar class
class TestConstantDollar < Minitest::Test
  attr_reader :accumulation_strategy_year_300, :accumulation_strategy_year_15673, :wealth_basic

  def setup
    @wealth_basic = Wealth.new(stocks: 1000, bonds: 1000, cash: 1000)
  end

  def test_a_variety_of_withdrawal_amounts
    assert_equal 3000, wealth_basic.total.dollars
    assert_equal 0.01, ConstantDollar.new({ strategy: "constant_dollar", withdrawal_amount: 0.01 }, {}).withdrawal(wealth_basic)
    assert_equal 2999.99, wealth_basic.total.dollars
    assert_equal 1, ConstantDollar.new({ strategy: "constant_dollar", withdrawal_amount: 1 }, {}).withdrawal(wealth_basic)
    assert_equal 2998.99, wealth_basic.total.dollars
    assert_equal 0, ConstantDollar.new({ strategy: "constant_dollar", withdrawal_amount: -1 }, {}).withdrawal(wealth_basic)
    assert_equal 2998.99, wealth_basic.total.dollars
    assert_equal 2998.98, ConstantDollar.new({ strategy: "constant_dollar", withdrawal_amount: 2998.98 }, {}).withdrawal(wealth_basic)
    assert_equal 0.01, wealth_basic.total.dollars
    assert_equal 0.01, ConstantDollar.new({ strategy: "constant_dollar", withdrawal_amount: 5000000 }, {}).withdrawal(wealth_basic)
    assert_equal 0, wealth_basic.total.dollars
    assert_equal 0, ConstantDollar.new({ strategy: "constant_dollar", withdrawal_amount: 5000000 }, {}).withdrawal(wealth_basic)
    assert_equal 0, wealth_basic.total.dollars
  end

  def test_min_and_max_withdrawal
    # TODO: Implement
    # Don't allow overwithdrawal even if min requires it
  end
end

# Test the ConstantPercentage class
class TestConstantPercentage < Minitest::Test
  attr_reader :accumulation_strategy_year_300, :accumulation_strategy_year_15673, :wealth_basic

  def setup
    @wealth_basic = Wealth.new(stocks: 1000, bonds: 1000, cash: 1000)
  end

  def test_a_variety_of_withdrawal_amounts
    assert_equal 3000, wealth_basic.total.dollars
    assert_equal 120, ConstantPercentage.new({ strategy: "constant_percentage", withdrawal_percentage: 4 }, {}).withdrawal(wealth_basic)
    assert_equal 2880, wealth_basic.total.dollars
    assert_equal 0, ConstantPercentage.new({ strategy: "constant_percentage", withdrawal_percentage: -4 }, {}).withdrawal(wealth_basic)
    assert_equal 2880, wealth_basic.total.dollars
    assert_equal 0.29, ConstantPercentage.new({ strategy: "constant_percentage", withdrawal_percentage: 0.01 }, {}).withdrawal(wealth_basic)
    assert_equal 2879.71, wealth_basic.total.dollars
    assert_equal 115.19, ConstantPercentage.new({ strategy: "constant_percentage", withdrawal_percentage: 4 }, {}).withdrawal(wealth_basic)
    assert_equal 2764.52, wealth_basic.total.dollars
    assert_equal 110.58, ConstantPercentage.new({ strategy: "constant_percentage", withdrawal_percentage: 4 }, {}).withdrawal(wealth_basic)
    assert_equal 2653.94, wealth_basic.total.dollars
    assert_equal 106.16, ConstantPercentage.new({ strategy: "constant_percentage", withdrawal_percentage: 4 }, {}).withdrawal(wealth_basic)
    assert_equal 2547.78, wealth_basic.total.dollars
    assert_equal 952.51, ConstantPercentage.new({ strategy: "constant_percentage", withdrawal_percentage: 37.386 }, {}).withdrawal(wealth_basic)
    assert_equal 1595.27, wealth_basic.total.dollars
    assert_equal 1435.74, ConstantPercentage.new({ strategy: "constant_percentage", withdrawal_percentage: 90 }, {}).withdrawal(wealth_basic)
    assert_equal 159.53, wealth_basic.total.dollars
    assert_equal 159.53, ConstantPercentage.new({ strategy: "constant_percentage", withdrawal_percentage: 200 }, {}).withdrawal(wealth_basic)
    assert_equal 0, wealth_basic.total.dollars
    assert_equal 0, ConstantPercentage.new({ strategy: "constant_percentage", withdrawal_percentage: 200 }, {}).withdrawal(wealth_basic)
    assert_equal 0, wealth_basic.total.dollars

  end
end

# rubocop:enable Style/NumericLiterals
