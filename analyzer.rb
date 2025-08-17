# frozen_string_literal: true

# require 'date'
require 'json'
require 'optparse'
require 'csv'

options = JSON.parse(File.read('defaults.json'), symbolize_names: true)
OptionParser.new do |opts|
  opts.banner = "Usage: analyzer.rb [options]"
  opts.on('-b BIRTH_YEAR', '--birth_year BIRTH_YEAR', Integer, 'Your birth year') { |v| options[:birth_year] = v }
  opts.on('-a AGE', '--age AGE', Integer, 'Age at start of simulation') { |v| options[:age_at_start] = v }
  opts.on('-y YEARS', '--age YEARS', Integer, 'How many years to simulate') { |v| options[:years_to_simulate] = v }
  opts.on('-w WEALTH', '--starting_wealth WEALTH', Integer, 'Wealth at start of simulation') { |v| options[:starting_wealth] = v }
  opts.on('-m MAX_SIMULATIONS', '--max_simulations MAX_SIMULATIONS', Integer, 'Max number of simulations to run') { |v| options[:max_simulations] = v }
  opts.on('-s PATTERN', '--simulation_pattern PATTERN', String, 'Source of market data') { |v| options[:simulation_pattern] = v }
  opts.on('-p PATH', '--strategy_path PATH', String, 'Path to strategy files to simulate') { |v| options[:strategy_path] = v }
end.parse!
# TODO: Validate options

def load_strategies(load_path)
  strategies = []
  load_pattern = File.join(load_path, '*.json')
  files_to_load = Dir[load_pattern]
  files_to_load.each do |file_to_load|
    strategies.append(load_strategy(file_to_load))
  end
end

def load_strategy(file_to_load)
  strat = JSON.parse(File.read(file_to_load), symbolize_names: true)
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

  if options[:simulation_pattern] == 'normal'
    puts "Not implemented"
  elsif options[:simulation_pattern] == 'normal_with_wrap'
    simulate_years(wrap: true, direction: :forward, years: options[:years_to_simulate])
  else
    raise "Unknown simulation pattern #{options[:simulation_pattern]}"
  end
end

def simulate_years(years:, wrap: false, direction: :forward)
  simulation_number = 1
  historical_data = load_market_data
  if direction == :forward
    sim_rows = historical_data.each.to_a
  elsif direction == :backwards
    sim_rows = historical_data.reverse_each.to_a
  end
  sim_rows.each_with_index do |sim_row, ii|
    puts "simulation_number: #{simulation_number}, index: #{ii}, starting year: #{sim_row[:year]}"
    inner_loop_sim_rows = sim_rows[ii, years]
    next if inner_loop_sim_rows.count < years && !wrap
    inner_loop_sim_rows += sim_rows.first(years - inner_loop_sim_rows.count) if inner_loop_sim_rows.count < years && wrap
    puts inner_loop_sim_rows.map{|r| r[:year]}.join(', ')
  end
end

def simulate_returns(returns)

end

simulate(options)
