# frozen_string_literal: true

# require 'date'
require 'json'
require 'optparse'
require 'csv'
require './classes'
using ArrayStats

options = JSON.parse(File.read('defaults.json'), symbolize_names: true)
OptionParser.new do |opts|
  opts.banner = "Usage: analyzer.rb [options]"
  opts.on('-b BIRTH_YEAR', '--birth_year BIRTH_YEAR', Integer, 'Your birth year') { |v| options[:birth_year] = v }
  opts.on('-a AGE', '--age AGE', Integer, 'Age at start of simulation') { |v| options[:age_at_start] = v }
  # TODO: Allow optional year at start instead of age at start
  opts.on('-y YEARS', '--years YEARS', Integer, 'How many years to simulate') { |v| options[:years_to_simulate] = v }
  opts.on('-w WEALTH', '--starting_wealth WEALTH', Integer, 'Wealth at start of simulation') { |v| options[:starting_wealth] = v }
  opts.on('-m MAX', '--max_simulations MAX', Integer, 'Max number of simulations to run') { |v| options[:max_simulations] = v }
  opts.on('-s PATTERN', '--simulation_pattern PATTERN', String, 'Source of market data') { |v| options[:simulation_pattern] = v }
  opts.on('-p PATH', '--strategy_path PATH', String, 'Path to strategy files to simulate') { |v| options[:strategy_path] = v }
  opts.on('--allocation ALLOCATION', Array, 'Portfolio allocation in the form of stocks,bonds,cash as percentages.  Example: --allocation 80,15,5') { |v| options[:allocation] = v.map &:to_f }
  opts.on('--start_years START_YEARS', Array, 'An array of starting years to test.  Example: --start_years 1965,1966,1967') { |v| options[:start_years] = v.map &:to_i }
end.parse!
# TODO: Validate options
# TODO: Option to determine how verbose the results should be displayed, 1 - Just strat summary, 2 - every start year, 3 - every simulation year

# puts "allocation: #{options[:allocation]}, stocks: #{options[:allocation][0]}"

def load_strategies(options)
  load_path = options[:strategy_path]
  strategies = []
  if File.extname(load_path) == '.json'
    files_to_load = [load_path]
  else
    load_pattern = File.join(load_path, '*.json')
    files_to_load = Dir[load_pattern]
  end
  files_to_load.each do |file_to_load|
    strategies.append(load_strategy(file_to_load, options))
  end
  puts "Loaded #{strategies.count} strategies"
  # puts "strategies: #{strategies}"
  return strategies
end

def load_strategy(file_to_load, options)
  strat = Strategy.new(File.read(file_to_load), options)
  return strat
end

# def find_strat_hash(strategy)
#   # Strip away white space and comments and desc, and text, and find hash, return 8 char string
# end

def load_market_data
  return CSV.read('historical_market_data.csv', headers: true, header_converters: :symbol, converters: %i[integer float])
  # TODO: warn if not found
end

# def display_result_hashes(result_hashes)
#   result_hashes.each do |strategy_hash, results|
#     result_string = "Results for strategy: #{results.first.strategy.get_year(1).strategy} (#{strategy_hash}) - "
#     # {min_wealth: 1239936.5, max_wealth: 1861830.28, mean_wealth: 1627397.49, median_wealth: 1690969.33, min_withdrawal: 60000.0, max_withdrawal: 89726.66, mean_withdrawal: 75951.22, median_withdrawal: 80007.39}
#     # TODO: Combine all these maps/selects into one loop
#     num_zero_runs = results.select { |result| result.stats[:min_wealth] <= 0 }.count
#     median_min_wealth = Money.new(results.map { |result| result.stats[:min_wealth] }.median * 100)
#     median_max_wealth = Money.new(results.map { |result| result.stats[:max_wealth] }.median * 100)
#     median_withdrawal = Money.new(results.map { |result| result.stats[:median_withdrawal] }.median * 100)
#     result_string += "num_zero_runs: #{num_zero_runs}, median_min_wealth: #{median_min_wealth}, median_max_wealth: #{median_max_wealth}, median_withdrawal: #{median_withdrawal}"
#     # TODO: Pretty print dollars, use Money class? Padding/alignment
#     puts result_string
#   end
# end

def display_full_results(results_array)
  puts "Found #{results_array.count} results"
  current_strategy = nil
  results_array.each do |result|
    puts "Results for strategy: #{result.strategy.display_strategy_names} (#{result.strategy.find_strategy_hash})" if current_strategy != result.strategy
    puts "#{result.years.first[:year]} #{result.stats}"
    current_strategy = result.strategy
  end
end

def simulate(options)
  # Look at options[:simulation_pattern] to determine what we're doing
  # Loop over years
  results_array = []
  result_hashes = Hash.new { |h, k| h[k] = [] }
  results = Results.new(options)
  strategies = load_strategies(options)
  puts "Options: #{options}" # TODO: Pretty print dollars
  # puts "strategies: #{strategies}"
  strategies.each do |strategy|
    # puts "Testing strategy #{strategy.get_year(1).strategy}"
    # TODO: patterns normal, wrap, reverse, random years, random values
    # TODO: allow min/max year used, blocklist of ignored years
    if options[:simulation_pattern] == 'normal'
      puts "Not implemented"
    elsif options[:simulation_pattern] == 'normal_with_wrap'
      results_for_this_strategy = simulate_years(wrap: true, direction: :forward, strategy: strategy, options: options)
      results_array += results_for_this_strategy
      result_hashes[strategy.find_strategy_hash] = results_for_this_strategy
      results.add_result(strategy, results_for_this_strategy)

    else
      raise "Unknown simulation pattern #{options[:simulation_pattern]}"
    end
  end
  display_full_results(results_array)
  # display_result_hashes(result_hashes)
  results.display_full_year_details
  results.display_result_hashes
end

def simulate_years(strategy:, options:, wrap: false, direction: :forward)
  # TODO: Move to method on strategy that just takes in options and decides the pattern
  years_to_simulate = options[:years_to_simulate]
  simulation_number = 0
  results_for_this_strategy = []
  historical_data = load_market_data
  if direction == :forward
    historical_years = historical_data.each.to_a
  elsif direction == :backwards
    historical_years = historical_data.reverse_each.to_a
  end
  historical_years.each_with_index do |starting_year, ii|
    next if options[:start_years] && !options[:start_years].include?(starting_year[:year])
    # A retirement run
    simulation_number += 1
    result = Result.new(strategy: strategy, simulation_pattern: 'todo', options: options)
    wealth = Wealth.new({ total: options[:starting_wealth], allocation: options[:allocation] })
    puts "simulation_number: #{simulation_number}, index: #{ii}, starting year: #{starting_year[:year]}"
    simulation_years = historical_years[ii, years_to_simulate]
    next if simulation_years.count < years_to_simulate && !wrap
    simulation_years += historical_years.first(years_to_simulate - simulation_years.count) if simulation_years.count < years_to_simulate && wrap
    simulation_years.each_with_index do |simulation_year, sim_year_index|
      # A single year in this retirement run
      # TODO: Is this 0 indexed?
      result.years[sim_year_index] = {
        year: simulation_year[:year],
        year_num: sim_year_index,
        starting_wealth: wealth.total.dollars,
        stock_real_return: simulation_year[:stock_real_return],
        bonds_real_return: simulation_year[:bonds_real_return],
        inflation_rate: simulation_year[:inflation_rate]
      }
      # {year_num: 1, year: 2008, stock_real_return: 0.07, bonds_real_return: 0.03, inflation_rate: 0.02, starting_wealth: 1000, ending_wealth: 1100, withdrawal: 250}
      withdrawal_amount = strategy.get_year(sim_year_index + 1).withdrawal(wealth)
      wealth.simulate_returns(simulation_year)
      wealth.rebalance(options[:allocation])
      result.years[sim_year_index][:withdrawal] = withdrawal_amount
      result.years[sim_year_index][:ending_wealth] = wealth.total.dollars
    end
    results_for_this_strategy.append(result)
    # puts simulation_years.map{|r| r[:year]}.join(', ')
  end
  return results_for_this_strategy
end

simulate(options)

puts "\n\nDone\n"

