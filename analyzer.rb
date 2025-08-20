# frozen_string_literal: true

# require 'date'
require 'json'
require 'optparse'
require 'csv'
require './classes'

options = JSON.parse(File.read('defaults.json'), symbolize_names: true)
OptionParser.new do |opts|
  opts.banner = "Usage: analyzer.rb [options]"
  opts.on('-b BIRTH_YEAR', '--birth_year BIRTH_YEAR', Integer, 'Your birth year') { |v| options[:birth_year] = v }
  opts.on('-a AGE', '--age AGE', Integer, 'Age at start of simulation') { |v| options[:age_at_start] = v }
  # TODO: Allow optional year at start instead of age at start
  opts.on('-y YEARS', '--age YEARS', Integer, 'How many years to simulate') { |v| options[:years_to_simulate] = v }
  opts.on('-w WEALTH', '--starting_wealth WEALTH', Integer, 'Wealth at start of simulation') { |v| options[:starting_wealth] = v }
  opts.on('-m MAX_SIMULATIONS', '--max_simulations MAX_SIMULATIONS', Integer, 'Max number of simulations to run') { |v| options[:max_simulations] = v }
  opts.on('-s PATTERN', '--simulation_pattern PATTERN', String, 'Source of market data') { |v| options[:simulation_pattern] = v }
  opts.on('-p PATH', '--strategy_path PATH', String, 'Path to strategy files to simulate') { |v| options[:strategy_path] = v }
  opts.on('--allocation ALLOCATION', Array, 'Portfolio allocation in the form of stocks,bonds,cash as percentages.  Example: --allocation 80,15,5') { |v| options[:allocation] = v.map &:to_f }
end.parse!
# TODO: Validate options

puts "allocation: #{options[:allocation]}, stocks: #{options[:allocation][0]}"

def load_strategies(load_path)
  strategies = []
  if File.extname(load_path) == '.json'
    files_to_load = [load_path]
  else
    load_pattern = File.join(load_path, '*.json')
    files_to_load = Dir[load_pattern]
  end
  files_to_load.each do |file_to_load|
    strategies.append(load_strategy(file_to_load))
  end
  puts "Loaded #{strategies.count} strategies"
  # puts "strategies: #{strategies}"
  return strategies
end

def load_strategy(file_to_load)
  # strat = JSON.parse(File.read(file_to_load), symbolize_names: true)
  strat = Strategy.new(File.read(file_to_load))
  return strat
  # Find hash
  # Check hash if present, and if they mismatch, create a new file and warn
  # Save hash to file if not already present
end

def find_strat_hash(strategy)
  # Strip away white space and comments and desc, and text, and find hash, return 8 char string
end

def load_market_data
  return CSV.read('historical_market_data.csv', headers: true, header_converters: :symbol, converters: %i[integer float])
  # TODO: warn if not found
end

def simulate(options)
  # Look at options[:simulation_pattern] to determine what we're doing
  # Loop over years
  strategies = load_strategies(options[:strategy_path])
  puts "strategies: #{strategies}"
  strategies.each do |strategy|
    puts "Testing strategy #{strategy.get_year(1).strategy}"
    if options[:simulation_pattern] == 'normal'
      puts "Not implemented"
    elsif options[:simulation_pattern] == 'normal_with_wrap'
      simulate_years(wrap: true, direction: :forward, strategy: strategy, options: options)
    else
      raise "Unknown simulation pattern #{options[:simulation_pattern]}"
    end
  end
end

def simulate_years(strategy:, options:, wrap: false, direction: :forward)
  years = options[:years_to_simulate]
  simulation_number = 0
  historical_data = load_market_data
  if direction == :forward
    starting_years = historical_data.each.to_a
  elsif direction == :backwards
    starting_years = historical_data.reverse_each.to_a
  end
  starting_years.each_with_index do |starting_year, ii|
    simulation_number += 1
    wealth = Wealth.new({ total: options[:starting_wealth], allocation: options[:allocation] })
    puts "simulation_number: #{simulation_number}, index: #{ii}, starting year: #{starting_year[:year]}"
    simulation_years = starting_years[ii, years]
    next if simulation_years.count < years && !wrap
    simulation_years += starting_years.first(years - simulation_years.count) if simulation_years.count < years && wrap
    simulation_years.each_with_index do |simulation_year, sim_year_index|
      strategy.get_year(sim_year_index + 1).withdrawal(wealth)
      wealth.simulate_returns(simulation_year)
      wealth.rebalance(options[:allocation])
    end
    # puts simulation_years.map{|r| r[:year]}.join(', ')
  end
end

simulate(options)

puts "\n\nDone\n"

