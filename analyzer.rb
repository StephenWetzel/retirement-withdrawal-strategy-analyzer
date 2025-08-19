# frozen_string_literal: true

# require 'date'
require 'json'
require 'optparse'
require 'csv'

# TODO: Move classes to files

# I have 4 options for dealing with money:
# 1. Use floats
# 2. Use Int cents
# 3. Use Money gem
# 4. Create my own simple class
# 1 has rounding errors, 2 also has rounding errors after doing float math, 3 I'm trying to avoid requiring additional gems, so I'm left with 4
class Money
  attr_accessor :value

  def initialize(value = 0)
    @value = value
  end

  def dollars=(value)
    @value = (value * 100).round
  end

  def dollars
    return (value / 100.0).round(2)
  end

  def cents=(value)
    @value = value.round
  end

  def cents
    return value
  end

  def to_s
    # TODO: Is this really the best way to do this?
    "$#{dollars.to_s.reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse}"
  end
end

# %w[stocks bonds cash].each do |name|
#   define_method "#{name}_dollars=" do |value|
#     puts "store #{value}"
#     instance_variable_set("@#{name}", value * 100)
#   end

#   define_method name.to_s do
#     (instance_variable_get("@#{name}") / 100.0).round(2)
#   end
# end

class Wealth
  attr_accessor :stocks, :bonds, :cash

  def initialize(args)
    @stocks = Money.new
    @bonds = Money.new
    @cash = Money.new
    if !args[:total].nil? && !args[:allocation].nil?
      @stocks.cents = args[:total] * args[:allocation][0] # allocation are whole number percentages (so effectively * 100)
      @bonds.cents = args[:total] * args[:allocation][1]
      @cash.cents = args[:total] * args[:allocation][2]
    elsif !args[:stocks].nil? && !args[:bonds].nil? && !args[:cash].nil?
      @stocks.cents = args[:stocks] * 100
      @bonds.cents = args[:bonds] * 100
      @cash.cents = args[:cash] * 100
    else
      raise "Invalid arguments passed to Wealth #{args}"
    end
  end

  # TODO: Define clone, clone each Money object

  def total
    return stocks.dollars + bonds.dollars + cash.dollars
  end

  def total_cents
    return stocks.cents + bonds.cents + cash.cents
  end

  def remainder_to_cash(total_cents)
    cash.cents = total_cents - stocks.cents - bonds.cents
  end

  def to_s
    "stocks: #{stocks}, bonds: #{bonds}, cash: #{cash}, total: #{total}"
  end

  def simulate_returns(returns, cash_percentage = 1.5)
    starting_wealth = clone
    puts "starting wealth: #{starting_wealth}"
    # <CSV::Row year:2016 stock_real_return:0.0944563173735895 bonds_real_return:-0.03258893833814591 inflation_rate:0.02074622132966919>

    # TODO: fees
    # Withdrawal for the year
    # sim returns
    # rebalance
    cash_rate = cash_percentage / 100.0
    # wealth_deltas = {}
    stocks.cents = (stocks.cents * returns[:stock_real_return]) + stocks.cents
    bonds.cents  = (bonds.cents * returns[:bonds_real_return]) + bonds.cents
    cash.cents   = (cash.cents * (cash_rate - returns[:inflation_rate])) + cash.cents
    puts "ending wealth #{self}"
  end

  def rebalance(allocation)
    starting_total_wealth_cents = total_cents
    stocks.cents = starting_total_wealth_cents * allocation[0] / 100.0
    bonds.cents  = starting_total_wealth_cents * allocation[1] / 100.0
    cash.cents   = remainder_to_cash(starting_total_wealth_cents) # Ensure we don't lose any pennies, if we come up with another kind of asset, this will have to be updated

    raise "Wealth changed during rebalancing (from #{starting_total_wealth_cents} to #{total_cents}" if (starting_total_wealth_cents - total_cents).abs.positive?
  end
end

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
  strategies = load_strategies(options[:strategy_path])
  strategies.each do |strategy|
    puts "Testing strategy #{strategy}"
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
    simulation_years.each do |simulation_year|
      simulate_withdrawals(strategy, wealth)
      wealth.simulate_returns(simulation_year)
      wealth.rebalance(options[:allocation])
    end
    # puts simulation_years.map{|r| r[:year]}.join(', ')
  end
end

def simulate_withdrawals(strategy, wealth)
  # TODO: Implement
end

simulate(options)

puts "\n\nDone\n"
