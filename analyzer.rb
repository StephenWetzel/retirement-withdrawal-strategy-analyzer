# frozen_string_literal: true

require 'json'
require 'optparse'
require 'csv'
require './classes'
using ArrayStats

VERSION = '0.1 (20250929)'
puts "Version #{VERSION}"

options = JSON.parse(File.read('defaults.json'), symbolize_names: true)
# TODO: Default options for some of these
OptionParser.new do |opts|
  opts.banner = "Usage: analyzer.rb [options]"
  opts.on('-a AGE', '--age_at_start AGE', Integer, 'Age at start of simulation')
  opts.on('-y YEARS', '--years_to_simulate YEARS', Integer, 'How many years to simulate your retirement')
  opts.on('-w WEALTH', '--starting_wealth WEALTH', Integer, 'Wealth at start of retirement')
  opts.on('-m MAX', '--max_runs MAX', Integer, 'Number of retirement runs to simulate per strategy.  Not used with historical data patterns')
  opts.on('-s PATTERN', '--simulation_pattern PATTERN', String, 'Source of market data', '(normal, normal_with_wrap, reverse, reverse_with_wrap, random_walk, random_walk_only_normal, random_years)')
  opts.on('-p PATH', '--strategy_path PATH', String, 'Path to strategy files to simulate')
  opts.on('--allocation ALLOCATION', Array, 'Portfolio allocation in the form of stocks,bonds,cash as percentages.', 'Example: --allocation 80,15,5') { |y| y.map &:to_f }
  opts.on('--start_years START_YEARS', Array, 'An array of starting years to test.', 'Example: --start_years 1965,1966,1967') { |y| y.map &:to_i }
  opts.on('-r LEVEL', '--results_detail_level LEVEL', Integer, 'What level of detail to display the results. 0 - none, 1 - strategy summaries, 2 - all runs, 3 - all simulation years')
  opts.on('-c', '--no_cents', TrueClass, 'Flag to suppress the displaying of cents.  Cents are still used for calculations')
  opts.on('--cash_interest_percentage PCT', Float, 'Interest rate on cash, unadjusted for inflation')
  opts.on('--historical_market_data_filename FILENAME', String, 'File that contains the historical market data')
  opts.on('--life_expectancy_data_filename FILENAME', String, 'File that contains the life expectancy data')
  opts.on('--descriptions', TrueClass, 'Show withdrawal strategy descriptions and exit')
  opts.on('-q', '--quiet', TrueClass, 'Suppress output.  The -r flag is independent of this and must be set to -r 0 to suppress all output.')
  opts.on('--jump_chance CHANCE', Integer, 'When using the random walk pattern, there is a 1 in x chance of jumping to a random year after every year')
  opts.on('--seed SEED', Integer, 'The seed used by the random number generator.  Using the same seed will produce the same results.')
  opts.on('--global_min_withdrawal AMOUNT', Integer, 'Minimum withdrawal limit to be used for all strategies, in addition to any withdrawal limit specified in the strategy.')
  opts.on('--global_max_withdrawal AMOUNT', Integer, 'Maximum withdrawal limit to be used for all strategies, in addition to any withdrawal limit specified in the strategy.')
  opts.on('-i', '--interactive', TrueClass, 'Interactive mode which allows you to examine results after simulation ends')
end.parse!(into: options)
# TODO: Should there be an options class?
# TODO: Validate options
# TODO: Aliases for some common variations of these?
# TODO: Show percent failures instead of num

options[:age_at_start] ||= 60
options[:years_to_simulate] ||= 30
options[:starting_wealth] ||= 1_000_000
options[:simulation_pattern] ||= 'normal'
options[:allocation] ||= [80, 15, 5]
options[:results_detail_level] ||= 1
options[:cash_interest_percentage] ||= 0.015
options[:historical_market_data_filename] ||= 'historical_market_data.csv'
options[:life_expectancy_data_filename] ||= 'life_expectancy_data.csv'
options[:seed] ||= Random.rand(100_000)
options[:max_runs] ||= 100

puts "Options: #{options}" unless options[:quiet]
raise "Allocation must add up to 100% #{options[:allocation]}" if options[:allocation].sum != 100
Money.display_cents = false if options[:no_cents]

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
