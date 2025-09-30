# frozen_string_literal: true

require_relative 'test_helper'
require_relative "../classes"

# rubocop:disable Style/NumericLiterals

class TestStrategyFull < Minitest::Test
  def setup
    options = { age_at_start: 40, starting_wealth: 1000000, simulation_pattern: "normal_with_wrap", years_to_simulate: 50, allocation: [80.0, 15.0, 5.0], cash_interest_percentage: 0.015, quiet: true, historical_market_data_filename: 'historical_market_data.csv' }
    life_expectancy = LifeExpectancy.new('life_expectancy_data.csv')

    four_pct_strat = {
      "description": "Constant 4% withdrawals",
      "years": [
        {
          "strategy_name": "constant_percentage",
          "withdrawal_percentage": 0.04,
          "additional_income": 0,
          "additional_spend": 0
        }
      ]
    }.to_json
    four_pct_strat = Strategy.new(options: options, life_expectancy:, strategy_num: 1, json: four_pct_strat)
    historical_years = ReturnsData.new(options)
    @four_pct_strat_results = four_pct_strat.simulate_years(options, historical_years)

    multi_strats = {
      "description": "Accumulation, then percentage, then constant dollar",
      "years": [
        {
          "strategy_name": "accumulation",
          "contribution_amount": 50000
        },
        {
          "strategy_name": "accumulation",
          "contribution_amount": "same"
        },
        {
          "strategy_name": "constant_percentage",
          "withdrawal_percentage": 0.04
        },
        {
          "strategy_name": "constant_percentage",
          "contribution_amount": "same"
        },
        {
          "strategy_name": "constant_percentage",
          "contribution_amount": "same"
        },
        {
          "strategy_name": "constant_dollar",
          "amount_to_withdrawal": 50000
        }
      ]
    }.to_json
    multi_strats = Strategy.new(json: multi_strats, options: options, life_expectancy: life_expectancy, strategy_num: 1)
    @multi_strats_results = multi_strats.simulate_years(options, historical_years)
  end

  # 1949 is the start of a particularly good run, including negative inflation
  # 1966 is the start of a particularly bad run
  # These numbers are generally taken from ficalc, allowing for small deltas in compounded calculations, but all should be well within a dollar

  def test_4_pct
    run_1949 = @four_pct_strat_results[78]
    run_1966 = @four_pct_strat_results[95]
    assert_equal 1976, run_1966.years[10][:year]
    assert_in_delta 537946.32, run_1966.years[10][:starting_wealth].dollars, 0.25
    assert_in_delta 21517.85, run_1966.years[10][:withdrawal].dollars, 0.01
    assert_equal 2015, run_1966.years[49][:year]
    assert_in_delta 1421339.47, run_1966.years[49][:starting_wealth].dollars, 0.25
    assert_in_delta 56853.58, run_1966.years[49][:withdrawal].dollars, 0.01

    assert_equal 1959, run_1949.years[10][:year]
    assert_in_delta 2459732.72, run_1949.years[10][:starting_wealth].dollars, 0.25
    assert_in_delta 98389.31, run_1949.years[10][:withdrawal].dollars, 0.01
    assert_equal 1998, run_1949.years[49][:year]
    assert_in_delta 4542928.58, run_1949.years[49][:starting_wealth].dollars, 0.25
    assert_in_delta 181717.14, run_1949.years[49][:withdrawal].dollars, 0.01
  end

  def test_multi_strats
    run_1966 = @multi_strats_results[95]

    assert_equal 1967, run_1966.years[1][:year]
    assert_in_delta 956235.02, run_1966.years[1][:starting_wealth].dollars, 0.25
    assert_in_delta 50000.00, run_1966.years[1][:withdrawal].dollars, 0.03
    assert_equal 1968, run_1966.years[2][:year]
    assert_in_delta 1137093.11, run_1966.years[2][:starting_wealth].dollars, 0.25
    assert_in_delta 45483.72, run_1966.years[2][:withdrawal].dollars, 0.03
    assert_equal 1970, run_1966.years[4][:year]
    assert_in_delta 953018.84, run_1966.years[4][:starting_wealth].dollars, 0.25
    assert_in_delta 38120.75, run_1966.years[4][:withdrawal].dollars, 0.03
    assert_equal 1971, run_1966.years[5][:year]
    assert_in_delta 911926.61, run_1966.years[5][:starting_wealth].dollars, 0.25
    assert_in_delta 50000.00, run_1966.years[5][:withdrawal].dollars, 0.03
    assert_equal 1989, run_1966.years[23][:year]
    assert_in_delta 82370.43, run_1966.years[23][:starting_wealth].dollars, 0.25
    assert_in_delta 50000.00, run_1966.years[23][:withdrawal].dollars, 0.03
    assert_equal 1990, run_1966.years[24][:year]
    assert_in_delta 39120.89, run_1966.years[24][:starting_wealth].dollars, 0.25
    assert_in_delta 39120.89, run_1966.years[24][:withdrawal].dollars, 0.03
    assert_equal 1991, run_1966.years[25][:year]
    assert_in_delta 0.00, run_1966.years[25][:starting_wealth].dollars, 0.25
    assert_in_delta 0.00, run_1966.years[25][:withdrawal].dollars, 0.03
  end
end

# rubocop:enable Style/NumericLiterals
