# frozen_string_literal: true

require_relative 'test_helper'
require_relative "../classes"

# rubocop:disable Style/NumericLiterals

# Test the Money class
class TestMoney < Minitest::Test
  def setup
    @money = Money.new(100)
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
  attr_reader :wealth, :wealth_only_stocks, :wealth_with_each, :wealth_large, :wealth_large_negatitve, :wealth_basic, :wealth_small, :wealth_all_stocks, :wealth_all_bonds

  def setup
    @wealth = Wealth.new(total: 12_345, allocation: [1, 11, 88])
    @wealth_only_stocks = Wealth.new(total: 987654321, allocation: [100, 0, 0])
    @wealth_with_each = Wealth.new(stocks: 123.45, bonds: 456.78, cash: 789.01)
    @wealth_large = Wealth.new(stocks: 123456789.1, bonds: 987654321.99, cash: 8651.59)
    @wealth_large_negatitve = Wealth.new(stocks: 123456789.1, bonds: -987654321.99, cash: 8651.59)
    @wealth_basic = Wealth.new(stocks: 1000, bonds: 1000, cash: 1000)
    @wealth_small = Wealth.new(stocks: 1.01, bonds: 1, cash: 1)
    @wealth_all_stocks = Wealth.new(stocks: 1000, bonds: 0, cash: 0)
    @wealth_all_bonds = Wealth.new(stocks: 0, bonds: 1000, cash: 0)

  end

  def test_that_allocation_assignment_works
    assert_equal 12_345, wealth.stocks.cents
    assert_equal 123.45, wealth.stocks.dollars
    assert_equal 135_795, wealth.bonds.cents
    assert_equal 1357.95, wealth.bonds.dollars
    assert_equal 1_086_360, wealth.cash.cents
    assert_equal 10_863.60, wealth.cash.dollars
    assert_equal 1_234_500, wealth.total.cents
    assert_equal 12_345, wealth.total.dollars
  end

  def test_that_allocation_assignment_works_with_only_stocks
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
    assert_equal 1369.24, wealth_with_each.total.dollars
    wealth_with_each.stocks.dollars = 123.44
    wealth_with_each.send(:recalc_total)
    assert_equal 1369.23, wealth_with_each.total.dollars
    wealth_with_each.stocks.dollars = 956.78
    wealth_with_each.send(:recalc_total)
    assert_equal 2202.57, wealth_with_each.total.dollars
  end

  def test_that_remainder_to_cash_works
    assert_equal 1369.24, wealth_with_each.total.dollars
    wealth_with_each.stocks.dollars = 123.44
    wealth_with_each.send(:remainder_to_cash, 1369.24 * 100)
    assert_equal 1369.24, wealth_with_each.total.dollars
    assert_equal 123.44, wealth_with_each.stocks.dollars
    assert_equal 789.02, wealth_with_each.cash.dollars
  end

  def test_to_s_handles_large_numbers
    assert_equal 'stocks: $123,456,789.10, bonds: $987,654,321.99, cash: $8,651.59, total: $1,111,119,762.68', wealth_large.send(:to_s)
  end

  def test_to_s_handles_negative_numbers
    assert_equal 'stocks: $123,456,789.10, bonds: $-987,654,321.99, cash: $8,651.59, total: $-864,188,881.30', wealth_large_negatitve.send(:to_s)
  end

  def test_simulate_returns_works
    returns = CSV::Row.new(%i[year stock_real_return bonds_real_return inflation_rate], [2000, 0.1, 0.03, 0.01], true)
    wealth_large.simulate_returns(returns, 0.015)
    assert_equal [135802468.01, 1017283951.65, 8694.42, 1153095114.08], [wealth_large.stocks.dollars, wealth_large.bonds.dollars, wealth_large.cash.dollars, wealth_large.total.dollars]

    returns = CSV::Row.new(%i[year stock_real_return bonds_real_return inflation_rate], [2000, -0.2, -0.1, 0.01], true)
    wealth_large.simulate_returns(returns, 0.015)
    assert_equal [108641974.41, 915555556.49, 8737.46, 1024206268.36], [wealth_large.stocks.dollars, wealth_large.bonds.dollars, wealth_large.cash.dollars, wealth_large.total.dollars]

    returns = CSV::Row.new(%i[year stock_real_return bonds_real_return inflation_rate], [2000, 0.5512, 0.1254, 0.0884], true)
    wealth_large.simulate_returns(returns, 0.015)
    assert_equal [168525430.7, 1030366223.27, 8148.22, 1198899802.19], [wealth_large.stocks.dollars, wealth_large.bonds.dollars, wealth_large.cash.dollars, wealth_large.total.dollars]

    returns = CSV::Row.new(%i[year stock_real_return bonds_real_return inflation_rate], [2000, 0, 0, -0.1], true)
    wealth_large.simulate_returns(returns, 0.015)
    assert_equal [168525430.7, 1030366223.27, 9189.38, 1198900843.35], [wealth_large.stocks.dollars, wealth_large.bonds.dollars, wealth_large.cash.dollars, wealth_large.total.dollars]
  end

  def test_simulate_returns_works_using_real_data
    historical_returns_string = <<~HISTORICAL_DATA
      year,stock_real_return,bonds_real_return,inflation_rate
      2000,-.08834824605552538,.14775750646242503,.03386809269162194
      2001,-.14135534259482485,.04420550083292096,.01551724137931032
      2002,-.22011220158004152,.10553618729781222,.02376910016977929
      2003,.19979281937731974,.011988541073214343,.018794914317302513
      2004,.09244680737821653,.0041177669068463985,.03255561584373301
      2005,.03541403830367562,-.0072384408209383855,.03415659485023648
      2006,.11416722207167318,-.0045437471763276616,.025406504065040636
      2007,.02139784829862279,.09149077192210564,.04081268582755193
      2008,-.39210277393775517,.1466626229710497,.0009141290064560437
      2009,.2653672270175871,-.0934180968046141,.027213311262058282
      2010,.12318659603234372,.04533672678173328,.014957235273143077
    HISTORICAL_DATA
    historical_returns_csv = CSV.parse(historical_returns_string, headers: true, header_converters: :symbol, converters: %i[integer float])
    expected_values = [
      [911.65, 1147.76, 981.75, 3041.16],
      [782.78, 1198.5, 981.25, 2962.53],
      [610.48, 1324.99, 972.85, 2908.32],
      [732.45, 1340.87, 969.23, 3042.55],
      [800.16, 1346.39, 952.75, 3099.3],
      [828.5, 1336.64, 935.1, 3100.24],
      [923.09, 1330.57, 925.61, 3179.27],
      [942.84, 1452.3, 902.65, 3297.79],
      [573.15, 1665.3, 915.35, 3153.8],
      [725.25, 1509.73, 904.47, 3139.45],
      [814.59, 1578.18, 904.51, 3297.28]
    ]

    assert_equal [1000, 1000, 1000, 3000], [wealth_basic.stocks.dollars, wealth_basic.bonds.dollars, wealth_basic.cash.dollars, wealth_basic.total.dollars]
    historical_returns_csv.each_with_index do |returns, ii|
      wealth_basic.simulate_returns(returns, 0.015)
      assert_equal expected_values[ii], [wealth_basic.stocks.dollars, wealth_basic.bonds.dollars, wealth_basic.cash.dollars, wealth_basic.total.dollars]
    end
  end

  def test_rebalance_works
    wealth_large.rebalance([80, 15, 5])
    assert_equal [888895810.14, 166667964.4, 55555988.14, 1111119762.68], [wealth_large.stocks.dollars, wealth_large.bonds.dollars, wealth_large.cash.dollars, wealth_large.total.dollars]

    wealth_large.rebalance([1.00, 2.00, 97.00])
    assert_equal [11111197.63, 22222395.25, 1077786169.8, 1111119762.68], [wealth_large.stocks.dollars, wealth_large.bonds.dollars, wealth_large.cash.dollars, wealth_large.total.dollars]

    wealth_large.rebalance([100, 0, 0])
    assert_equal [1111119762.68, 0, 0, 1111119762.68], [wealth_large.stocks.dollars, wealth_large.bonds.dollars, wealth_large.cash.dollars, wealth_large.total.dollars]

    wealth_large.rebalance([33.33, 33.33, 33.34])
    assert_equal [370336216.9, 370336216.9, 370447328.88, 1111119762.68], [wealth_large.stocks.dollars, wealth_large.bonds.dollars, wealth_large.cash.dollars, wealth_large.total.dollars]
  end

  def test_rebalance_doesnt_lose_or_create_pennies
    wealth_small.rebalance([33.33, 33.33, 33.34])
    assert_equal [1, 1, 1.01, 3.01], [wealth_small.stocks.dollars, wealth_small.bonds.dollars, wealth_small.cash.dollars, wealth_small.total.dollars]
    wealth_small.rebalance([79.91, 15.12, 4.97])
    assert_equal [2.41, 0.46, 0.14, 3.01], [wealth_small.stocks.dollars, wealth_small.bonds.dollars, wealth_small.cash.dollars, wealth_small.total.dollars]
  end

  def test_withdrawal_works
    assert_equal 0, wealth_basic.withdrawal(-1)
    assert_equal [1000, 1000, 1000, 3000], [wealth_basic.stocks.dollars, wealth_basic.bonds.dollars, wealth_basic.cash.dollars, wealth_basic.total.dollars]

    assert_equal 3, wealth_basic.withdrawal(3)
    assert_equal [999, 999, 999, 2997], [wealth_basic.stocks.dollars, wealth_basic.bonds.dollars, wealth_basic.cash.dollars, wealth_basic.total.dollars]

    assert_equal 300, wealth_basic.withdrawal(300)
    assert_equal [899, 899, 899, 2697], [wealth_basic.stocks.dollars, wealth_basic.bonds.dollars, wealth_basic.cash.dollars, wealth_basic.total.dollars]

    assert_equal 283.78, wealth_basic.withdrawal(283.78)
    assert_equal [804.41, 804.41, 804.40, 2413.22], [wealth_basic.stocks.dollars, wealth_basic.bonds.dollars, wealth_basic.cash.dollars, wealth_basic.total.dollars]

    assert_equal 2413.21, wealth_basic.withdrawal(2413.21)
    assert_equal [0, 0, 0.01, 0.01], [wealth_basic.stocks.dollars, wealth_basic.bonds.dollars, wealth_basic.cash.dollars, wealth_basic.total.dollars]

    assert_equal 0.01, wealth_basic.withdrawal(1)
    assert_equal [0, 0, 0, 0], [wealth_basic.stocks.dollars, wealth_basic.bonds.dollars, wealth_basic.cash.dollars, wealth_basic.total.dollars]
  end

  def test_withdrawal_works_with_only_stocks
    assert_equal 1, wealth_all_stocks.withdrawal(1)
    assert_equal [999, 0, 0, 999], [wealth_all_stocks.stocks.dollars, wealth_all_stocks.bonds.dollars, wealth_all_stocks.cash.dollars, wealth_all_stocks.total.dollars]

    assert_equal 783.45, wealth_all_stocks.withdrawal(783.45)
    assert_equal [215.55, 0, 0, 215.55], [wealth_all_stocks.stocks.dollars, wealth_all_stocks.bonds.dollars, wealth_all_stocks.cash.dollars, wealth_all_stocks.total.dollars]

    assert_equal 215.55, wealth_all_stocks.withdrawal(999)
    assert_equal [0, 0, 0, 0], [wealth_all_stocks.stocks.dollars, wealth_all_stocks.bonds.dollars, wealth_all_stocks.cash.dollars, wealth_all_stocks.total.dollars]

    assert_equal 0, wealth_all_stocks.withdrawal(0.01)
    assert_equal [0, 0, 0, 0], [wealth_all_stocks.stocks.dollars, wealth_all_stocks.bonds.dollars, wealth_all_stocks.cash.dollars, wealth_all_stocks.total.dollars]
  end

  def test_withdrawal_works_with_only_bonds
    assert_equal 1, wealth_all_bonds.withdrawal(1)
    assert_equal [0, 999, 0, 999], [wealth_all_bonds.stocks.dollars, wealth_all_bonds.bonds.dollars, wealth_all_bonds.cash.dollars, wealth_all_bonds.total.dollars]

    assert_equal 998.99, wealth_all_bonds.withdrawal(998.99)
    assert_equal [0, 0.01, 0, 0.01], [wealth_all_bonds.stocks.dollars, wealth_all_bonds.bonds.dollars, wealth_all_bonds.cash.dollars, wealth_all_bonds.total.dollars]

    assert_equal 0.01, wealth_all_bonds.withdrawal(1)
    assert_equal [0, 0, 0, 0], [wealth_all_bonds.stocks.dollars, wealth_all_bonds.bonds.dollars, wealth_all_bonds.cash.dollars, wealth_all_bonds.total.dollars]
  end

  def test_contribute_works
    assert_equal 3, wealth_basic.contribute(3)
    assert_equal [1001, 1001, 1001, 3003], [wealth_basic.stocks.dollars, wealth_basic.bonds.dollars, wealth_basic.cash.dollars, wealth_basic.total.dollars]

    assert_equal 300, wealth_basic.contribute(300)
    assert_equal [1101, 1101, 1101, 3303], [wealth_basic.stocks.dollars, wealth_basic.bonds.dollars, wealth_basic.cash.dollars, wealth_basic.total.dollars]

    assert_equal 856498756947, wealth_basic.contribute(856498756947)
    assert_equal [285499586750, 285499586750, 285499586750, 856498760250], [wealth_basic.stocks.dollars, wealth_basic.bonds.dollars, wealth_basic.cash.dollars, wealth_basic.total.dollars]

    assert_equal 0.01, wealth_basic.contribute(0.01)
    assert_equal [285499586750, 285499586750, 285499586750.01, 856498760250.01], [wealth_basic.stocks.dollars, wealth_basic.bonds.dollars, wealth_basic.cash.dollars, wealth_basic.total.dollars]

    assert_equal 0, wealth_basic.contribute(-1)
    assert_equal [285499586750, 285499586750, 285499586750.01, 856498760250.01], [wealth_basic.stocks.dollars, wealth_basic.bonds.dollars, wealth_basic.cash.dollars, wealth_basic.total.dollars]
  end

  def test_allocation_works
    assert_equal 0.333333, wealth_basic.find_allocation(:stocks).round(6)
    assert_equal 0.333333, wealth_basic.find_allocation(:bonds).round(6)
    assert_equal 0.333333, wealth_basic.find_allocation(:cash).round(6)
    assert_equal 1, wealth_only_stocks.find_allocation(:stocks).round(6)
    assert_equal 0, wealth_only_stocks.find_allocation(:bonds).round(6)
    assert_equal 0, wealth_only_stocks.find_allocation(:cash).round(6)
    assert_equal 0.01, wealth.find_allocation(:stocks).round(6)
    assert_equal 0.11, wealth.find_allocation(:bonds).round(6)
    assert_equal 0.88, wealth.find_allocation(:cash).round(6)
    # TODO: Test 0 wealth
  end

  # def print_allocations(stocks_pct, bonds_pct, cash_pct)
  #   proc { puts "stocks_pct: #{stocks_pct}, bonds_pct: #{bonds_pct}, cash_pct: #{cash_pct}" }
  # end

  def test_allocation_random
    (0..100).each do |ii|
      stocks_pct = rand(0..10000) / 100.0
      bonds_pct = (rand(0..((100.0 - stocks_pct) * 100.0)) / 100.0).round(2)
      cash_pct = (100.0 - stocks_pct - bonds_pct).round(2)
      random_wealth = Wealth.new(total: 1000, allocation: [stocks_pct, bonds_pct, cash_pct])
      stocks_allocation = (random_wealth.find_allocation(:stocks) * 100).round(4)
      bonds_allocation = (random_wealth.find_allocation(:bonds) * 100).round(4)
      cash_allocation = (random_wealth.find_allocation(:cash) * 100).round(4)
      result = stocks_pct == stocks_allocation && bonds_pct == bonds_allocation && cash_pct == cash_allocation
      assert result, "Starting allocations #{[stocks_pct, bonds_pct, cash_pct]}, do not match ending allocations #{[stocks_allocation, bonds_allocation, cash_allocation]}, iteration #{ii}"
    end
  end
end

# TODO: ArrayStats

# rubocop:enable Style/NumericLiterals
