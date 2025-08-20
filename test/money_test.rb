# frozen_string_literal: true

require "minitest/autorun"
require "minitest/reporters"
require "classes"
Minitest::Reporters.use!

# rubocop:disable Style/NumericLiterals

# Test the Money class
class TestMoney < Minitest::Test
  def setup
    @money = Money.new(10_000)
  end

  def test_that_dollars_works
    assert_equal 100, @money.dollars
  end

  def test_that_cents_works
    assert_equal 10_000, @money.cents
  end

  def test_that_assigning_dollars_works
    @money.dollars = 124.01
    assert_equal 12_401, @money.cents
    assert_equal 124.01, @money.dollars
  end

  def test_that_assigning_cents_works
    @money.cents = 5743
    assert_equal 5743, @money.cents
    assert_equal 57.43, @money.dollars
  end

  def test_that_to_s_works
    @money.dollars = 1_234_567_890.12
    assert_equal '$1,234,567,890.12', @money.to_s
  end
end

# Test the Wealth class
class TestWealth < Minitest::Test
  def setup
    @wealth = Wealth.new(total: 12_345, allocation: [1, 11, 88])
  end

  def test_that_allocation_assignment_works
    assert_equal 12_345, @wealth.stocks.cents
    assert_equal 123.45, @wealth.stocks.dollars
    assert_equal 135_795, @wealth.bonds.cents
    assert_equal 1357.95, @wealth.bonds.dollars
    assert_equal 1_086_360, @wealth.cash.cents
    assert_equal 10_863.60, @wealth.cash.dollars
    assert_equal 1_234_500, @wealth.total.cents
    assert_equal 12_345, @wealth.total.dollars
  end

  def test_that_allocation_assignment_works_with_only_stocks
    wealth_only_stocks = Wealth.new(total: 987654321, allocation: [100, 0, 0])
    assert_equal 98765432100, wealth_only_stocks.stocks.cents
    assert_equal 987654321, wealth_only_stocks.stocks.dollars
    assert_equal 0, wealth_only_stocks.bonds.cents
    assert_equal 0, wealth_only_stocks.bonds.dollars
    assert_equal 0, wealth_only_stocks.cash.cents
    assert_equal 0, wealth_only_stocks.cash.dollars
    assert_equal 98765432100, wealth_only_stocks.total.cents
    assert_equal 987654321, wealth_only_stocks.total.dollars
  end

  def test_that_assigning_stocks_bonds_cash_individually_works
    wealth_with_each = Wealth.new(stocks: 123.45, bonds: 456.78, cash: 789.01)
    assert_equal 12345, wealth_with_each.stocks.cents
    assert_equal 123.45, wealth_with_each.stocks.dollars
    assert_equal 45678, wealth_with_each.bonds.cents
    assert_equal 456.78, wealth_with_each.bonds.dollars
    assert_equal 78901, wealth_with_each.cash.cents
    assert_equal 789.01, wealth_with_each.cash.dollars
    assert_equal 136924, wealth_with_each.total.cents
    assert_equal 1369.24, wealth_with_each.total.dollars
  end

  def test_doesnt_lose_pennies
    wealth_one_penny = Wealth.new(total: 0.01, allocation: [33, 33, 34])
    assert_equal 0, wealth_one_penny.stocks.cents
    assert_equal 0, wealth_one_penny.stocks.dollars
    assert_equal 0, wealth_one_penny.bonds.cents
    assert_equal 0, wealth_one_penny.bonds.dollars
    assert_equal 1, wealth_one_penny.cash.cents
    assert_equal 0.01, wealth_one_penny.cash.dollars
    assert_equal 1, wealth_one_penny.total.cents
    assert_equal 0.01, wealth_one_penny.total.dollars
  end

  def test_that_recalc_total_works
    wealth_with_each = Wealth.new(stocks: 123.45, bonds: 456.78, cash: 789.01)
    assert_equal 1369.24, wealth_with_each.total.dollars
    wealth_with_each.stocks.dollars = 123.44
    wealth_with_each.recalc_total
    assert_equal 1369.23, wealth_with_each.total.dollars
    wealth_with_each.stocks.dollars = 956.78
    wealth_with_each.recalc_total
    assert_equal 2202.57, wealth_with_each.total.dollars
  end

  def test_that_remainder_to_cash_works
    wealth_with_each = Wealth.new(stocks: 123.45, bonds: 456.78, cash: 789.01)
    assert_equal 1369.24, wealth_with_each.total.dollars
    wealth_with_each.stocks.dollars = 123.44
    wealth_with_each.remainder_to_cash(1369.24 * 100)
    assert_equal 1369.24, wealth_with_each.total.dollars
    assert_equal 123.44, wealth_with_each.stocks.dollars
    assert_equal 789.02, wealth_with_each.cash.dollars
  end
end

# rubocop:enable Style/NumericLiterals
