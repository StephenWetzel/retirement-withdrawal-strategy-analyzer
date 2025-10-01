# frozen_string_literal: true

require 'json'
require 'optparse'
require 'csv'
require './classes'
using ArrayStats

VERSION = '0.1 (20250930)'
puts "Version #{VERSION}"
options = Options.new.options

def load_strategies(options)
  # historical_returns = HistoricalReturns.new(options[:historical_market_data_filename])
  life_expectancy = LifeExpectancy.new(options[:life_expectancy_data_filename])

  load_path = options[:strategy_path]
  strategies = []
  if File.extname(load_path) == '.json'
    files_to_load = [load_path]
  else
    load_pattern = File.join(load_path, '*.json')
    files_to_load = Dir[load_pattern]
  end
  files_to_load.each_with_index do |file_to_load, file_idx|
    strategies.append(load_strategy(file_to_load, options, life_expectancy, file_idx))
  end
  puts "Loaded #{strategies.count} strategies" unless options[:quiet]
  return strategies
end

def load_strategy(file_to_load, options, life_expectancy, strategy_num)
  strat = Strategy.new(file_to_load:, options:, life_expectancy:, strategy_num:)
  return strat
end

def simulate(options)
  # Loop over years
  historical_years = ReturnsData.new(options)
  results = Results.new(options)
  strategies = load_strategies(options)
  puts "\nSimulating..." unless options[:quiet]
  strategies.each do |strategy|
    # TODO: allow min/max year used, blocklist of ignored years
    results_for_this_strategy = strategy.simulate_years(options, historical_years)
    results.add_result(strategy, results_for_this_strategy)
  end
  results.display_full_year_details if options[:results_detail_level] >= 3 # details of every simulation year
  results.display_runs_for_all_strategies if options[:results_detail_level] >= 2
  results.display_strategy_summary if options[:results_detail_level] >= 1 # summary of strategies
  return historical_years, results
end

if options[:descriptions]
  Strategy.show_class_descriptions
else
  historical_years, results = simulate(options)
end

# TODO: Hold at end and ask user if they want to do anything else
# Save results, show details for random choices, compare algorithm performances, show results in more details for specific years/strategies, show details of a specific strategy
# Show details stats for 1 strat, 1%/10% percentile (top and bottom) withdrawal, wealth

if options[:interactive] && !options[:descriptions]
  menu = Menu.new(results, historical_years)
  menu.main_menu
end

puts "\n\nDone\n" unless options[:quiet]
