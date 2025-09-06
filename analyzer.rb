# frozen_string_literal: true

# require 'date'
require 'json'
require 'optparse'
require 'csv'
require './classes'
using ArrayStats

VERSION = '0.1 (20250905)'
puts "Version #{VERSION}"

options = JSON.parse(File.read('defaults.json'), symbolize_names: true)
# TODO: Default options for some of these
OptionParser.new do |opts|
  opts.banner = "Usage: analyzer.rb [options]"
  opts.on('-b BIRTH_YEAR', '--birth_year BIRTH_YEAR', Integer, 'Your birth year')
  opts.on('-a AGE', '--age_at_start AGE', Integer, 'Age at start of simulation')
  # TODO: Allow specifying a different age_at_end rather than just assuming age_at_start + years_to_simulate
  # TODO: Allow optional year at start instead of age at start
  opts.on('-y YEARS', '--years_to_simulate YEARS', Integer, 'How many years to simulate')
  opts.on('-w WEALTH', '--starting_wealth WEALTH', Integer, 'Wealth at start of simulation')
  opts.on('-m MAX', '--max_simulations MAX', Integer, 'Max number of simulations to run')
  opts.on('-s PATTERN', '--simulation_pattern PATTERN', String, 'Source of market data', '(normal, normal_with_wrap, reverse, reverse_with_wrap)')
  opts.on('-p PATH', '--strategy_path PATH', String, 'Path to strategy files to simulate')
  opts.on('--allocation ALLOCATION', Array, 'Portfolio allocation in the form of stocks,bonds,cash as percentages.', 'Example: --allocation 80,15,5') { |y| y.map &:to_f }
  opts.on('--start_years START_YEARS', Array, 'An array of starting years to test.', 'Example: --start_years 1965,1966,1967') { |y| y.map &:to_i }
  opts.on('-r LEVEL', '--results_detail_level LEVEL', Integer, 'What level of detail to display the results')
  opts.on('--no_cents', TrueClass, 'Flag to suppress the displaying of cents')
  # TODO: file paths for returns and life expectancy data
  # TODO: Add cash_percentage
end.parse!(into: options)
# TODO: Validate options

Money.display_cents = false if options[:no_cents]

def load_strategies(options)
  historical_returns = HistoricalReturns.new('historical_market_data.csv')
  life_expectancy = LifeExpectancy.new('life_expectancy_data.csv')

  load_path = options[:strategy_path]
  strategies = []
  if File.extname(load_path) == '.json'
    files_to_load = [load_path]
  else
    load_pattern = File.join(load_path, '*.json')
    files_to_load = Dir[load_pattern]
  end
  files_to_load.each do |file_to_load|
    strategies.append(load_strategy(file_to_load, options, historical_returns, life_expectancy))
  end
  puts "Loaded #{strategies.count} strategies"
  return strategies
end

def load_strategy(file_to_load, options, historical_returns, life_expectancy)
  strat = Strategy.new(File.read(file_to_load), options, historical_returns, life_expectancy)
  return strat
end

def simulate(options)
  # Loop over years
  results = Results.new(options)
  strategies = load_strategies(options)
  puts "Options: #{options}" # TODO: Pretty print dollars
  strategies.each do |strategy|
    # TODO: allow min/max year used, blocklist of ignored years
    results_for_this_strategy = strategy.simulate_years(options)
    results.add_result(strategy, results_for_this_strategy)
  end
  results.display_strategy_summary if options[:results_detail_level] >= 1 # summary of strategies
  results.display_runs if options[:results_detail_level] >= 2
  results.display_full_year_details if options[:results_detail_level] >= 3 # details of every simulation year
end

simulate(options)

# TODO: Hold at end and ask user if they want to do anything else
# Save results, show details for random choices, compare algorithm performances, show results in more details for specific years/strategies

puts "\n\nDone\n"

