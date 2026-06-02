# frozen_string_literal: true

require 'json'
require 'optparse'
require 'csv'
require 'digest'

# Provide basic statistics functions like median and mean
module ArrayStats
  refine Array do
    def median
      return nil if empty?
      sorted = sort
      (sorted[(length - 1) / 2] + sorted[length / 2]) / 2.0
    end

    def mean
      return nil if empty?
      sum.to_f / size
    end
  end
end

# Allow for colorized output in the console
module StringColors
  refine String do
    # rubocop:disable Style/SingleLineMethods
    def basic_color(code)
      "\e[#{code}m#{self}\e[0m"
    end

    def basic_fg_color(code)
      "\e[#{code}m#{self}\e[39m"
    end

    def basic_bg_color(code)
      "\e[#{code}m#{self}\e[49m"
    end

    def eight_bit_fg_color(code)
      "\e[38:5:#{code}m#{self}\e[39m"
    end

    def eight_bit_bg_color(code)
      "\e[48:5:#{code}m#{self}\e[49m"
    end

    def black;   basic_fg_color(30) end
    def red;     basic_fg_color(31) end
    def green;   basic_fg_color(32) end
    def brown;   basic_fg_color(33) end
    def blue;    basic_fg_color(34) end
    def magenta; basic_fg_color(35) end
    def cyan;    basic_fg_color(36) end
    def gray;    basic_fg_color(37) end

    def bg_black;   basic_bg_color(40) end
    def bg_red;     basic_bg_color(41) end
    def bg_green;   basic_bg_color(42) end
    def bg_brown;   basic_bg_color(43) end
    def bg_blue;    basic_bg_color(44) end
    def bg_magenta; basic_bg_color(45) end
    def bg_cyan;    basic_bg_color(46) end
    def bg_gray;    basic_bg_color(47) end

    def bg_gray_1;  eight_bit_bg_color(232) end
    def bg_gray_2;  eight_bit_bg_color(233) end
    def bg_gray_3;  eight_bit_bg_color(234) end
    def bg_gray_4;  eight_bit_bg_color(235) end
    def bg_gray_5;  eight_bit_bg_color(236) end
    def bg_gray_6;  eight_bit_bg_color(237) end
    def bg_gray_7;  eight_bit_bg_color(238) end
    def bg_gray_8;  eight_bit_bg_color(239) end
    def bg_gray_9;  eight_bit_bg_color(240) end
    def bg_gray_10; eight_bit_bg_color(241) end
    def bg_gray_11; eight_bit_bg_color(242) end
    def bg_gray_12; eight_bit_bg_color(243) end
    def bg_gray_13; eight_bit_bg_color(244) end
    def bg_gray_14; eight_bit_bg_color(245) end
    def bg_gray_15; eight_bit_bg_color(246) end
    def bg_gray_16; eight_bit_bg_color(247) end
    def bg_gray_17; eight_bit_bg_color(248) end
    def bg_gray_18; eight_bit_bg_color(249) end
    def bg_gray_19; eight_bit_bg_color(250) end
    def bg_gray_20; eight_bit_bg_color(251) end
    def bg_gray_21; eight_bit_bg_color(252) end
    def bg_gray_22; eight_bit_bg_color(253) end
    def bg_gray_23; eight_bit_bg_color(254) end
    def bg_gray_24; eight_bit_bg_color(255) end

    def fg_gray_1;  eight_bit_fg_color(232) end
    def fg_gray_2;  eight_bit_fg_color(233) end
    def fg_gray_3;  eight_bit_fg_color(234) end
    def fg_gray_4;  eight_bit_fg_color(235) end
    def fg_gray_5;  eight_bit_fg_color(236) end
    def fg_gray_6;  eight_bit_fg_color(237) end
    def fg_gray_7;  eight_bit_fg_color(238) end
    def fg_gray_8;  eight_bit_fg_color(239) end
    def fg_gray_9;  eight_bit_fg_color(240) end
    def fg_gray_10; eight_bit_fg_color(241) end
    def fg_gray_11; eight_bit_fg_color(242) end
    def fg_gray_12; eight_bit_fg_color(243) end
    def fg_gray_13; eight_bit_fg_color(244) end
    def fg_gray_14; eight_bit_fg_color(245) end
    def fg_gray_15; eight_bit_fg_color(246) end
    def fg_gray_16; eight_bit_fg_color(247) end
    def fg_gray_17; eight_bit_fg_color(248) end
    def fg_gray_18; eight_bit_fg_color(249) end
    def fg_gray_19; eight_bit_fg_color(250) end
    def fg_gray_20; eight_bit_fg_color(251) end
    def fg_gray_21; eight_bit_fg_color(252) end
    def fg_gray_22; eight_bit_fg_color(253) end
    def fg_gray_23; eight_bit_fg_color(254) end
    def fg_gray_24; eight_bit_fg_color(255) end

    def bold;           "\e[1m#{self}\e[22m" end
    def italic;         "\e[3m#{self}\e[23m" end
    def underline;      "\e[4m#{self}\e[24m" end
    def blink;          "\e[5m#{self}\e[25m" end
    def reverse_color;  "\e[7m#{self}\e[27m" end
    def strike;         "\e[9m#{self}\e[29m" end
    # rubocop:enable Style/SingleLineMethods
  end
end

# Helpers for text, and using format()
module TextHelper
  def find_format_string(input)
    "%#{input.to_s.length}s"
  end

  def find_format_string_for_dollars(input)
    return find_format_string(input.to_s) if input.instance_of? Money
    return find_format_string(Money.new(input).to_s)
  end

  def format_pct(pct)
    return format('%6.2f%%', (100.0 * pct).round(2))
  end

  def format_list(items_hash, spacer = ', ')
    output = ''
    is_first = true
    items_hash.each do |name, value|
      this_spacer = is_first ? '' : spacer
      output += "#{this_spacer}#{name}: #{value}" unless value.nil?
      is_first = false
    end
    return output
  end
end

# Parse and store command line arguments
class Options
  attr_accessor :options

  def initialize(default_options_file = 'defaults.json')
    @default_options_file = default_options_file
    @messages = []
    assign_defaults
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
    end.parse!(into: @options)
    # TODO: Aliases for some common variations of these?
    # TODO: Show percent failures instead of num

    puts "Options: #{@options}" unless @options[:quiet]
    Money.display_cents = false if @options[:no_cents]
    validate
    @messages.each { |message| puts message } unless @options[:quiet]
  end

  private

  def defaults_file
    return File.read(@default_options_file) if File.file?(@default_options_file)
    @messages.append("No #{@default_options_file} file found")
    return '{}'
  end

  def assign_defaults
    @options = JSON.parse(defaults_file, symbolize_names: true)
    @options[:age_at_start] ||= 60
    @options[:years_to_simulate] ||= 30
    @options[:starting_wealth] ||= 1_000_000
    @options[:simulation_pattern] ||= 'normal'
    @options[:allocation] ||= [80, 15, 5]
    @options[:results_detail_level] ||= 1
    @options[:cash_interest_percentage] ||= 0.015
    @options[:historical_market_data_filename] ||= 'historical_market_data.csv'
    @options[:life_expectancy_data_filename] ||= 'life_expectancy_data.csv'
    @options[:strategy_path] ||= 'strategies/'
    @options[:seed] ||= Random.rand(100_000)
    @options[:max_runs] ||= 100
    @options[:jump_chance] ||= 10
  end

  def test_file(key, rule)
    return true if options[key] && rule[:file_must_exist] && !File.file?(options[key])
    return true if options[key] && rule[:path_must_exist] && !File.exist?(options[key])
    return false
  end

  def validate
    # TODO: Validate arrays
    validation_rules = {
      age_at_start: { min: 0, max: 150, required: true },
      years_to_simulate: { min: 0, max: 150, required: true },
      starting_wealth: { min: 0, required: true },
      max_runs: { min: 0, max: 999_999, required: true },
      results_detail_level: { min: 0, max: 3, required: true },
      jump_chance: { min: 0, required: true },
      global_min_withdrawal: { min: 0 },
      global_max_withdrawal: { min: 0 },
      historical_market_data_filename: { file_must_exist: true, required: true },
      life_expectancy_data_filename: { file_must_exist: true, required: true },
      strategy_path: { path_must_exist: true, required: true }
    }

    validation_rules.each do |key, rule|
      raise "Value missing for #{key}" if rule[:required] && options[key].nil?
      raise "Invalid value #{options[key]} for #{key} (must be greater than or equal to #{rule[:min]})" if options[key] && rule[:min] && options[key] < rule[:min]
      raise "Invalid value #{options[key]} for #{key} (must be less than or equal to #{rule[:max]})" if options[key] && rule[:max] && options[key] > rule[:max]
      raise "Invalid value #{options[key]} for #{key} (File or Folder does not exist)" if test_file(key, rule)
    end

    raise "Allocation must add up to 100% #{options[:allocation]}" if @options[:allocation].sum != 100
  end
end

# I have 4 options for dealing with money:
# 1. Use floats
# 2. Use Int cents
# 3. Use Money gem
# 4. Create my own simple class
# 1 has rounding errors, 2 also has rounding errors after doing float math, 3 I'm trying to avoid requiring additional gems, so I'm left with 4
class Money
  @display_cents = true
  attr_accessor :value

  class << self
    attr_accessor :display_cents
  end

  def initialize(value = 0)
    @value = (value * 100).round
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
    cents_format = self.class.display_cents ? '%.2f' : '%.0f'
    "$#{format(cents_format, dollars).reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse}"
  end
end

# The user's wealth, including stocks, bonds, and cash.  Made up of 3 Money objects
class Wealth
  attr_accessor :stocks, :bonds, :cash, :total

  def initialize(args)
    @stocks = Money.new
    @bonds = Money.new
    @cash = Money.new
    @total = Money.new
    if !args[:total].nil? && !args[:allocation].nil?
      @stocks.cents = args[:total] * args[:allocation][0] # allocation are whole number percentages (so effectively * 100)
      @bonds.cents = args[:total] * args[:allocation][1]
      @cash.cents = (args[:total] * 100) - @stocks.cents - @bonds.cents
    elsif !args[:stocks].nil? && !args[:bonds].nil? && !args[:cash].nil?
      @stocks.cents = args[:stocks] * 100
      @bonds.cents = args[:bonds] * 100
      @cash.cents = args[:cash] * 100
    else
      raise "Invalid arguments passed to Wealth #{args}"
    end
    @total.cents = @stocks.cents + @bonds.cents + @cash.cents
  end

  # TODO: Define clone, clone each Money object

  def simulate_returns(returns, cash_interest_percentage = 0.015)
    # <CSV::Row year:2016 stock_real_return:0.0944563173735895 bonds_real_return:-0.03258893833814591 inflation_rate:0.02074622132966919>
    # TODO: Account for fees on stocks and bonds

    stocks.cents = (stocks.cents * returns[:stock_real_return]) + stocks.cents
    bonds.cents  = (bonds.cents * returns[:bonds_real_return]) + bonds.cents
    cash.cents   = (cash.cents / (1 + returns[:inflation_rate]) * (1 + cash_interest_percentage))
    recalc_total
  end

  def rebalance(allocation)
    if (100 - allocation.sum).abs > 0.01
      raise "Allocation #{allocation} does not add up to 100% (#{allocation.sum}%)"
    elsif allocation.sum != 100
      # Handle floating point rounding issues
      # print "Warning, adjusting allocation from #{allocation} to "
      allocation[2] = (100 - allocation[0] - allocation[1]).round(4)
      # puts allocation.to_s
    end
    starting_total_wealth_cents = total.cents
    stocks.cents = starting_total_wealth_cents * allocation[0] / 100.0
    bonds.cents  = starting_total_wealth_cents * allocation[1] / 100.0
    cash.cents   = remainder_to_cash(starting_total_wealth_cents) # Ensure we don't lose any pennies, if we come up with another kind of asset, this will have to be updated
    recalc_total

    raise "Wealth changed during rebalancing (from #{starting_total_wealth_cents} to #{total.cents}" if (starting_total_wealth_cents - total.cents).abs.positive?
  end

  def withdrawal(amount)
    amount = amount.round(2)
    return 0 if amount <= 0
    return 0 if total.cents <= 0
    amount = total.dollars if amount > total.dollars
    amount_cents = (amount * 100).round
    correct_final_cents = total.cents - amount_cents
    withdrawn_stocks_cents = (amount_cents * (stocks.cents / total.cents.to_f)).round
    withdrawn_bonds_cents = withdrawn_stocks_cents < amount_cents ? (amount_cents * (bonds.cents / total.cents.to_f)).round : 0
    # withdrawn_cash_cents = amount_cents * (cash.cents / total.cents.to_f)
    withdrawn_cash_cents = (amount_cents - withdrawn_stocks_cents - withdrawn_bonds_cents)
    stocks.cents -= withdrawn_stocks_cents
    bonds.cents -= withdrawn_bonds_cents
    cash.cents -= withdrawn_cash_cents

    withdrawn_total_cents = withdrawn_stocks_cents + withdrawn_bonds_cents + withdrawn_cash_cents
    raise "Incorrect amount #{withdrawn_total_cents} withdrawn for request #{amount_cents}" if withdrawn_total_cents != amount_cents
    withdrawn_total_dollars = (withdrawn_total_cents / 100.0).round(2)
    raise "Withdrawn amount #{withdrawn_total_dollars} does not match requested amount #{amount}" if withdrawn_total_dollars != amount
    recalc_total
    raise "Incorrect total #{total.cents} after withdrawal, should be #{correct_final_cents}" if total.cents != correct_final_cents
    return withdrawn_total_dollars
  end

  def contribute(amount)
    amount = amount.round(2)
    amount_cents = (amount * 100).round
    return 0 if amount <= 0
    contributed_stocks_cents = ((amount * 100) * (stocks.cents / total.cents.to_f)).round
    contributed_bonds_cents = ((amount * 100) * (bonds.cents / total.cents.to_f)).round
    contributed_cash_cents = (amount_cents - contributed_stocks_cents - contributed_bonds_cents)
    stocks.cents += contributed_stocks_cents
    bonds.cents += contributed_bonds_cents
    cash.cents += contributed_cash_cents

    contributed_total_cents = contributed_stocks_cents + contributed_bonds_cents + contributed_cash_cents
    contributed_total_dollars = (contributed_total_cents / 100.0).round(2)
    raise "Contributed amount #{contributed_total_dollars} does not match requested amount #{amount}" if contributed_total_dollars != amount
    recalc_total
    return contributed_total_dollars
  end

  def find_allocation(type)
    temp = nil
    temp = stocks if type == :stocks
    temp = bonds if type == :bonds
    temp = cash if type == :cash
    raise "Unknown type #{type}" if temp.nil?

    return temp.cents.to_f / total.cents
  end

  private

  def recalc_total
    total.cents = stocks.cents + bonds.cents + cash.cents
  end

  def remainder_to_cash(total_cents)
    cash.cents = total_cents - stocks.cents - bonds.cents
  end

  def to_s
    "stocks: #{stocks}, bonds: #{bonds}, cash: #{cash}, total: #{total}"
    # "stocks: #{stocks.class}, bonds: #{bonds.class}, cash: #{cash.class}, total: #{total.class}"
  end
end

# Overall results of the entire simulation.  A collection of Result objects.  Used for displaying results at end of simulation
class Results
  using ArrayStats
  using StringColors
  include TextHelper
  attr_accessor :strategy_results, :options, :wealth_format, :withdrawal_format, :name_format

  def initialize(options)
    @options = options
    @strategy_results = Hash.new { |h, k| h[k] = [] }
  end

  def add_result(strategy, results_for_this_strategy)
    strategy_results[strategy.strategy_hash] = { strategy: strategy, run_results: results_for_this_strategy }
  end

  def overall_superlatives
    @overall_superlatives ||= begin
      superlatives = { overall_max_wealth: 0, overall_min_wealth: Float::INFINITY, overall_max_withdrawal: 0, overall_min_withdrawal: Float::INFINITY }
      strategy_results.each_value do |strategy_result|
        strategy_result[:run_results].each do |run_result|
          superlatives[:overall_max_wealth] = run_result.stats[:max_wealth].dollars if run_result.stats[:max_wealth].dollars > superlatives[:overall_max_wealth]
          superlatives[:overall_min_wealth] = run_result.stats[:min_wealth].dollars if run_result.stats[:min_wealth].dollars < superlatives[:overall_min_wealth]
          superlatives[:overall_max_withdrawal] = run_result.stats[:max_withdrawal].dollars if run_result.stats[:max_withdrawal].dollars > superlatives[:overall_max_withdrawal]
          superlatives[:overall_min_withdrawal] = run_result.stats[:min_withdrawal].dollars if run_result.stats[:min_withdrawal].dollars < superlatives[:overall_min_withdrawal]
          superlatives[:overall_longest_strat_short_name] = strategy_result[:strategy].short_name.to_s if strategy_result[:strategy].short_name.to_s.length > superlatives[:overall_longest_strat_short_name].to_s.length
        end
      end
      @wealth_format = find_format_string_for_dollars(superlatives[:overall_max_wealth])
      @withdrawal_format = find_format_string_for_dollars(superlatives[:overall_max_withdrawal])
      @name_format = find_format_string(superlatives[:overall_longest_strat_short_name])
      superlatives
    end
  end

  # TODO: Some sort of comparison, maybe specify a default strat and show percent differences from that

  def display_strategy_summary
    # A summary of each strategy
    puts "\nSummary results for strategies:"
    strategy_results.each do |strategy_hash, strategy_result|
      strategy = strategy_result[:strategy]
      overall_superlatives
      result_string = "#{format('%2d', strategy.strategy_num)} #{strategy_hash} #{format(name_format, strategy.short_name)} - "
      # {min_wealth: 1239936.5, max_wealth: 1861830.28, mean_wealth: 1627397.49, median_wealth: 1690969.33, min_withdrawal: 60000.0, max_withdrawal: 89726.66, mean_withdrawal: 75951.22, median_withdrawal: 80007.39}
      # TODO: Combine all these maps/selects into one loop
      num_zero_runs = strategy_result[:run_results].select { |result| result.stats[:min_wealth].dollars <= 0 }.count
      # median_min_wealth = Money.new(strategy_result[:run_results].map { |result| result.stats[:min_wealth].dollars }.median)
      # median_max_wealth = Money.new(strategy_result[:run_results].map { |result| result.stats[:max_wealth].dollars }.median)
      # TODO: This median of medians approach is not the same thing as a median of all sim years
      median_withdrawal = Money.new(strategy_result[:run_results].map { |result| result.stats[:median_withdrawal].dollars }.median)
      min_withdrawal = Money.new(strategy_result[:run_results].map { |result| result.stats[:min_withdrawal].dollars }.min)
      max_withdrawal = Money.new(strategy_result[:run_results].map { |result| result.stats[:max_withdrawal].dollars }.max)
      min_final_wealth = Money.new(strategy_result[:run_results].map { |result| result.stats[:final_wealth].dollars }.min)
      median_final_wealth = Money.new(strategy_result[:run_results].map { |result| result.stats[:final_wealth].dollars }.median)
      max_final_wealth = Money.new(strategy_result[:run_results].map { |result| result.stats[:final_wealth].dollars }.max)
      # TODO: Allow showing these as ratios to the median strategy
      # TODO: Show failures as percentage or num
      # TODO: Show num/pct where portfolio grew to 2x/3x/5x start (allow defining what x qualifies)
      # TODO: Allow defining what is a failure
      # TODO: Show percentiles (like 10/90% wealth, withdrawal)
      # TODO: Show results for first x years
      # TODO: Determine which of above to do as options or via the end menu
      num_zero_runs = num_zero_runs.positive? ? format('%3s', num_zero_runs).red : format('%3s', num_zero_runs)
      result_string += "Zero runs: #{num_zero_runs}/#{strategy_result[:run_results].count}"
      result_string += ", Min Final: #{format(wealth_format, min_final_wealth)}, Median Final: #{format(wealth_format, median_final_wealth)}, Max Final: #{format(wealth_format, max_final_wealth)}"
      result_string += ", Withdrawals - Min: #{format(withdrawal_format, min_withdrawal)}, Max: #{format(withdrawal_format, max_withdrawal)}, Median: #{format(withdrawal_format, median_withdrawal)}"
      # TODO: Handle setting colors inside these lines without resetting the bg color
      # TODO: Color best value for each stat, like highest median withdrawal green, highest median final
      result_string = (strategy.strategy_num % 2).zero? ? result_string.bg_gray_3.fg_gray_22 : result_string.bg_gray_6.fg_gray_22

      puts result_string
    end
  end

  def display_runs_for_all_strategies
    # Results of every run (starting year)
    overall_superlatives
    strategy_results.each_key do |strategy_hash|
      display_runs(strategy_hash:)
    end
  end

  def display_runs(strategy_hash:, show_index: false)
    strategy_result = strategy_results[strategy_hash]
    index_format = find_format_string(strategy_result[:run_results].count)
    puts "\nResults for every run in strategy: #{strategy_result[:strategy].display_strategy_names} (#{strategy_hash})"
    strategy_result[:run_results].each_with_index do |result, ii|
      output = show_index ? "#{format(index_format, ii)} " : ''
      output += "Run #{result.years.first[:year]}"
      output += " Wealth - Min: #{format(wealth_format, result.stats[:min_wealth])}, Max: #{format(wealth_format, result.stats[:max_wealth])}, Mean: #{format(wealth_format, result.stats[:mean_wealth])}, Median: #{format(wealth_format, result.stats[:median_wealth])}"
      output += ", Withdrawals - Min: #{format(withdrawal_format, result.stats[:min_withdrawal])}, Max: #{format(withdrawal_format, result.stats[:max_withdrawal])}, Mean: #{format(withdrawal_format, result.stats[:mean_withdrawal])}, Median: #{format(withdrawal_format, result.stats[:median_withdrawal])}"
      puts output
    end
  end

  def display_full_year_details
    # Full details of every simulation year
    strategy_results.each do |strategy_hash, strategy_result|
      puts "\nResults for all simulation years in strategy: #{strategy_result[:strategy].display_strategy_names} (#{strategy_hash})"
      strategy_result[:run_results].each &:display_all_years
    end
  end
end

# Stores the result from a single retirement run, starting at a year and proceeding for however long the retirement is
class Result
  using ArrayStats
  using StringColors
  include TextHelper
  attr_accessor :options, :years, :strategy_hash

  def initialize(strategy:, options:)
    @strategy_hash = strategy.strategy_hash
    @options = options
    @years = [] # {year_num: 1, year: 2008, stock_real_return: 0.07, bonds_real_return: 0.03, inflation_rate: 0.02, starting_wealth: 1000, ending_wealth: 1100, withdrawal: 250}

    # TODO: Results we want to capture: min/max withdrawal, hit 0?, unable to meet min limit?, end/start total value ratio, mean/median spending
  end

  def stats
    @stats ||= begin
      starting_wealths = years.map { |y| y[:starting_wealth].dollars }
      ending_wealths = years.map { |y| y[:ending_wealth].dollars }
      withdrawals = years.map { |y| y[:withdrawal].dollars }
      # TODO: Add num of years at min/max
      # min_wealth only considers start of year value, not end of year, some strategies intentionally go to 0 at end
      stats_hash = { min_wealth: Money.new(starting_wealths.min), max_wealth: Money.new(ending_wealths.max), mean_wealth: Money.new(ending_wealths.mean.round(2)), median_wealth: Money.new(ending_wealths.median.round(2)) }
      stats_hash.merge!({ final_wealth: Money.new(starting_wealths.last) })
      stats_hash.merge!({ min_withdrawal: Money.new(withdrawals.min), max_withdrawal: Money.new(withdrawals.max), mean_withdrawal: Money.new(withdrawals.mean.round(2)), median_withdrawal: Money.new(withdrawals.median.round(2)) })
      stats_hash
    end
  end

  def display_all_years(message: nil, show_returns: false)
    puts "\nRun starting at #{years.first[:year]}#{message}"
    wealth_format = find_format_string_for_dollars(stats[:max_wealth])
    withdrawal_format = find_format_string_for_dollars(stats[:max_withdrawal])
    years.each_with_index do |year, ii|
      result_string = "Year #{year[:year]} - Age #{format('%3s', year[:age])} - Starting Wealth: #{format(wealth_format, year[:starting_wealth])}, Withdrawal: #{format(withdrawal_format, year[:withdrawal])}, Ending Wealth: #{format(wealth_format, year[:ending_wealth])}"
      result_string += ", Stock Returns: #{format_pct(year[:stock_real_return])}, Bond Returns: #{format_pct(year[:bonds_real_return])}, Inflation Rate: #{format_pct(year[:inflation_rate])}" if show_returns
      result_string = (ii % 2).zero? ? result_string.bg_gray_3.fg_gray_22 : result_string.bg_gray_6.fg_gray_22
      puts result_string
    end
  end
end

# Loads generic data from CSVs, will be subclassed for different types of data
class DataLoader
  attr_reader :file_name

  def initialize(file_name)
    @file_name = file_name
  end

  def data
    @data ||= CSV.open(file_name, headers: true, header_converters: :symbol, converters: %i[integer float]).map(&:to_h)
    # TODO: warn if not found, validate expected columns
  end
end

# Load historical returns data from CSV, shared for entire simulation
class HistoricalReturns < DataLoader
  def first_year
    @first_year ||= data.first[:year]
  end

  def last_year
    @last_year ||= data.last[:year]
  end

  def for_year(year)
    year_idx = year - first_year
    selected_year = data[year_idx]
    raise "Year not found #{year}" if selected_year.nil?
    raise "Incorrect year found" if selected_year[:year] != year
    return selected_year
  end
end

# Load life expectancy data, contains various sources in a single file
class LifeExpectancy < DataLoader
  def life_expectancy_data
    @life_expectancy_data ||= begin
      temp_array = []
      data.each do |data_row|
        temp_array[data_row[:age]] = data_row
      end
      @data = [] if defined?(@data)
      temp_array
    end
  end

  def for_age(age, source = 'irs_590_2024')
    source = source.to_sym
    # <CSV::Row age:0 irs_590_2013:82.4 ha2_spreadsheet:92.4 irs_590_2024:84.6>
    life_expectancy_row = life_expectancy_data[age]
    raise "No life expectancy data found for age #{age}" if life_expectancy_row.nil?

    # TODO: age not found, source not found?
    return life_expectancy_row[source]
  end
end

# A set of returns to use for a single run.  Can be historical returns, or could be random data.  A strategy should perform the same given the same ReturnsData object.
class ReturnsData
  def self.historical_returns(file_name)
    @historical_returns ||= HistoricalReturns.new(file_name)
  end

  attr_accessor :batches, :seed

  def initialize(options)
    # Relevant options: start_years, years_to_simulate, max_runs, simulation_pattern, historical_market_data_filename
    @seed = options[:seed]
    @historical_market_data_filename = options[:historical_market_data_filename]
    @batches = generate_returns(options)
  end

  private

  def historical_returns
    self.class.historical_returns(@historical_market_data_filename)
  end

  def rng
    @rng ||= Random.new(seed)
  end

  def generate_returns(options)
    start_years = options[:start_years]
    years_to_simulate = options[:years_to_simulate]
    max_runs = options[:max_runs]
    jump_chance = options[:jump_chance]

    if %w[normal forward forwards].include? options[:simulation_pattern]
      return generate_historical_returns(false, :forward, start_years, years_to_simulate)
    elsif %w[normal_with_wrap forward_with_wrap forwards_with_wrap].include? options[:simulation_pattern]
      return generate_historical_returns(true, :forward, start_years, years_to_simulate)
    elsif options[:simulation_pattern] == 'reverse'
      return generate_historical_returns(false, :backwards, start_years, years_to_simulate)
    elsif options[:simulation_pattern] == 'reverse_with_wrap'
      return generate_historical_returns(true, :backwards, start_years, years_to_simulate)
    elsif options[:simulation_pattern] == 'random_walk'
      return generate_random_walk(jump_chance: jump_chance, max_runs: max_runs, years_to_simulate: years_to_simulate, only_forward: false)
    elsif %w[random_walk_only_normal random_walk_only_forward random_walk_only_forwards].include? options[:simulation_pattern]
      return generate_random_walk(jump_chance: jump_chance, max_runs: max_runs, years_to_simulate: years_to_simulate, only_forward: true)
    elsif options[:simulation_pattern] == 'random_years'
      return generate_random_years(max_runs, years_to_simulate)
    else
      # TODO: random values?
      raise "Unknown simulation pattern #{options[:simulation_pattern]}"
    end
  end

  def generate_random_years(max_runs, years_to_simulate)
    # This could just be a call to generate_random_walk with jump_chance 1, but I'd rather make a dedicated method for this
    batches = []
    (1..max_runs).each do
      current_batch = []
      (1..years_to_simulate).each do
        current_year = rng.rand(historical_returns.first_year..historical_returns.last_year)
        current_return = historical_returns.for_year(current_year)
        current_batch.append(current_return)
      end
      batches.append(current_batch)
    end
    return batches
  end

  def generate_random_walk(jump_chance:, max_runs:, years_to_simulate:, only_forward: false)
    # Choose random year, random direction
    # Add to array, step to next year, wrap if needed
    # Every step take 1 in jump_chance of jumping to a new random year and direction

    batches = []
    direction = :forward if only_forward
    (1..max_runs).each do
      current_batch = []
      current_year = rng.rand(historical_returns.first_year..historical_returns.last_year)
      direction = rng.rand(2) == 1 ? :forward : :backwards unless only_forward
      (1..years_to_simulate).each do
        current_return = historical_returns.for_year(current_year)
        current_batch.append(current_return)
        # TODO: Does jump_chance have to be an integer
        if rng.rand(jump_chance).zero?
          # Random jump
          current_year = rng.rand(historical_returns.first_year..historical_returns.last_year)
          direction = rng.rand(2) == 1 ? :forward : :backwards unless only_forward
        else
          # Step to new year
          direction == :forward ? current_year += 1 : current_year -= 1
          current_year = historical_returns.first_year if current_year > historical_returns.last_year
          current_year = historical_returns.last_year if current_year < historical_returns.first_year
        end
      end
      batches.append(current_batch)
    end
    return batches
  end

  def generate_historical_returns(wrap, direction, start_years, years_to_simulate)
    # If wrap is true then we're going to go through every historical year and generate a batch of years_to_simulate length for it
    # If wrap is false then we're going to stop when we hit the limit of available years
    if direction == :forward
      historical_years = historical_returns.data.each.to_a
    elsif direction == :backwards
      historical_years = historical_returns.data.reverse_each.to_a
    end
    batches = []
    historical_years.each_with_index do |starting_year, ii|
      next if start_years && !start_years.include?(starting_year[:year])
      simulation_years = historical_years[ii, years_to_simulate]
      next if simulation_years.count < years_to_simulate && !wrap
      simulation_years += historical_years.first(years_to_simulate - simulation_years.count) if simulation_years.count < years_to_simulate && wrap
      batches.append(simulation_years)
    end
    return batches
  end
end

# A single generic strategy for a retirement.  Will be tested over many runs.  Consists of many YearStrategy objects, which will be specific strategies for each year.
class Strategy
  include TextHelper
  extend TextHelper
  attr_accessor :years, :description, :short_name, :strategy_num, :file_to_load, :life_expectancy, :options

  def self.show_class_descriptions
    strategy_class_mapping.each_value do |strategy_class|
      puts "\n#{strategy_class.instance_variable_get('@friendly_name')} - #{strategy_class.instance_variable_get('@class_description')}"
      puts format_list(strategy_class.instance_variable_get('@properties_descriptions'), "\n")
    end

    puts "\nProperties available in all strategies"
    puts format_list(YearStrategy.instance_variable_get('@properties_descriptions'), "\n")
  end

  def self.strategy_class_mapping
    {
      accumulation: Accumulation,
      constant_dollar: ConstantDollar,
      constant_percentage: ConstantPercentage,
      one_over_n: OneOverN,
      variable_percentage_withdrawal: VariablePercentageWithdrawal,
      dynamic_safe_withdrawal_rate: DynamicSafeWithdrawalRate,
      endowment: Endowment,
      guyton_klinger: GuytonKlinger,
      ninity_five_percent_rule: NinityFivePercentRule,
      cape_based: CapeBased,
      sensible_withdrawals: SensibleWithdrawals,
      hebeler_autopilot_1: HebelerAutopilot1,
      hebeler_autopilot_2: HebelerAutopilot2,
      vanguard_dynamic_spending: VanguardDynamicSpending,
      simple_dynamic_percentage: SimpleDynamicPercentage
    }
  end

  def self.get_strategy_class(strategy_name)
    strategy_class = strategy_class_mapping[strategy_name.to_sym]
    # TODO: Support 'same' as a strategy_name
    raise "Unknown strategy `#{strategy_name}`" if strategy_class.nil?
    return strategy_class
  end

  def self.convert_years(strategy, options)
    # Loop over year_hashes array and convert them to the appropriate classes, as well as fill in blanks
    year_objs = []
    prior_year_obj = nil
    prior_year_hash = nil
    year_hashes = strategy[:years]
    default_values = strategy[:default_values]
    gradient_years = convert_gradient_to_years(strategy[:gradient_values], options[:years_to_simulate]) unless strategy[:gradient_values].nil?
    # TODO: What if there is both a global and years for same keys?
    year_idx = 0
    (1..options[:years_to_simulate]).each do |year_num|
      age = options[:age_at_start] + year_num - 1
      years_remaining = options[:years_to_simulate] - (year_num - 1)
      if !prior_year_hash.nil? && !prior_year_hash[:repeat_for_years].nil? && prior_year_hash[:repeat_for_years] > 1
        year_hash = prior_year_hash
        year_hash[:repeat_for_years] = year_hash[:repeat_for_years] - 1
      else
        year_hash = year_hashes&.[](year_idx) || prior_year_hash
        year_idx += 1
      end
      strategy_name = year_hash&.[](:strategy_name) || default_values&.[](:strategy_name)
      gradient_for_year = gradient_years&.[](year_num)
      year_obj = get_strategy_class(strategy_name).new(year_hash: year_hash, prior_year: prior_year_obj, default_values: default_values, gradient_for_year: gradient_for_year, year_num: year_num, age: age, years_remaining: years_remaining, options: options)
      year_objs.append(year_obj)
      prior_year_hash = year_hash
      prior_year_obj = year_obj
    end
    return year_objs
  end

  def self.convert_gradient_to_years(gradient_values, years_to_simulate)
    gradient_years = []
    gradient_values.each do |gradient|
      key = gradient[:param].to_sym
      num_years = (gradient[:number_of_years] || years_to_simulate) - 1
      starting_year = gradient[:starting_year] || 1
      # TODO: Test to make sure we are starting on the first simulation year
      ending_year = starting_year + num_years
      if gradient[:start].is_a? Array
        delta_per_year = []
        gradient[:start].each_with_index do |_value, gradient_idx|
          delta_per_year[gradient_idx] = (gradient[:end][gradient_idx].to_f - gradient[:start][gradient_idx]) / num_years
        end
        (starting_year..ending_year).each_with_index do |year_num, year_idx|
          value_array = delta_per_year.map.with_index { |delta, delta_idx| (gradient[:start][delta_idx] + (year_idx * delta)).round(4) }
          gradient_years[year_num] = { key => value_array }
        end
      elsif gradient[:start].is_a? Numeric
        delta_per_year = (gradient[:end].to_f - gradient[:start]) / num_years
        (starting_year..ending_year).each_with_index do |year_num, year_idx|
          value = (gradient[:start] + (year_idx * delta_per_year)).round(4)
          gradient_years[year_num] = { key => value }
        end
      else
        raise "Invalid type #{gradient[:start].class} for gradient #{gradient[:start]}"
      end
    end
    return gradient_years
  end

  def duplicate?(strategies)
    strategies.each do |strategy|
      if strategy_hash == strategy.strategy_hash
        puts "Not adding strategy #{short_name} (#{file_to_load}) because it is a duplicate of #{strategy.short_name} (#{strategy.file_to_load})" unless options[:quiet]
        return true
      end
    end
    return false
  end

  def initialize(options:, life_expectancy:, strategy_num:, file_to_load: nil, json: nil)
    raise "Strategy must have either file_to_load or json" if file_to_load.nil? && json.nil?
    json = File.read(file_to_load) unless file_to_load.nil?
    begin
      strategy_json = JSON.parse(json, symbolize_names: true)
    rescue JSON::ParserError => e
      puts e
      puts "Error parsing json file #{file_to_load}" unless file_to_load.nil?
      raise e
    end
    @years = self.class.convert_years(strategy_json, options)
    @description = strategy_json[:description]
    @short_name = strategy_json[:short_name]
    @strategy_num = strategy_num
    @file_to_load = file_to_load
    @life_expectancy = life_expectancy
    @options = options

    strategy_hash
  end

  def get_year(year_num)
    return nil if year_num <= 0
    return years.last if year_num > @years.count
    return years[year_num - 1]
  end

  def strategy_hash
    # TODO: Check hash if present, and if they mismatch, create a new file and warn
    @strategy_hash ||= (Digest::SHA256.hexdigest significant_properties.to_s).hex.to_s(36)[0, 8]
  end

  def strategy_name_hashes
    # Get a list of all the strategies used, and for how many years
    @strategy_name_hashes ||= begin
      strategy_name_hashes = []
      current_strategy_name = nil
      years_count = 0
      years.each do |year|
        strategy_name = year.friendly_name || year.strategy_name
        if current_strategy_name && strategy_name != current_strategy_name
          strategy_name_hashes.append({ strategy_name: current_strategy_name, years: years_count })
          years_count = 0
        end
        years_count += 1
        current_strategy_name = strategy_name
      end
      strategy_name_hashes.append({ strategy_name: current_strategy_name, years: years_count })
      strategy_name_hashes
    end
  end

  def display_strategy_names
    displayed_names = ""
    strategy_name_hashes.each_with_index do |strategy_name_hash, ii|
      if ii.zero?
        displayed_names += "#{strategy_name_hash[:strategy_name]} (#{strategy_name_hash[:years]})"
      else
        displayed_names += ", #{strategy_name_hash[:strategy_name]} (#{strategy_name_hash[:years]})"
      end
    end
    return displayed_names
  end

  def display_all_strategy_years
    years.each do |year|
      puts format_list(year.properties)
    end
  end

  def simulate_years(options, historical_years)
    start_dt = Time.now
    print "#{format('%2d', strategy_num)} #{strategy_hash} #{short_name} - #{display_strategy_names} - #{file_to_load}" unless options[:quiet]
    simulation_number = 0
    results_for_this_strategy = []
    historical_years.batches.each do |retirement_run|
      simulation_number += 1
      result = Result.new(strategy: self, options: options)
      wealth = Wealth.new({ total: options[:starting_wealth], allocation: options[:allocation] })
      retirement_run.each_with_index do |simulation_year, sim_year_index|
        # A single year in this retirement run
        # TODO: Is this 0 indexed?
        strategy_year = get_year(sim_year_index + 1)
        result.years[sim_year_index] = {
          year: simulation_year[:year],
          age: strategy_year.age,
          year_num: sim_year_index,
          starting_wealth: Money.new(wealth.total.dollars),
          stock_real_return: simulation_year[:stock_real_return],
          bonds_real_return: simulation_year[:bonds_real_return],
          inflation_rate: simulation_year[:inflation_rate]
        }
        # {year_num: 1, year: 2008, stock_real_return: 0.07, bonds_real_return: 0.03, inflation_rate: 0.02, starting_wealth: 1000, ending_wealth: 1100, withdrawal: 250}
        # TODO: What does get_year return for year 0? it should probably be nil
        withdrawal_amount = strategy_year.withdrawal(wealth, get_year(sim_year_index), result, simulation_year, life_expectancy)
        wealth.simulate_returns(simulation_year, options[:cash_interest_percentage])
        wealth.rebalance(strategy_year.allocation || options[:allocation])
        result.years[sim_year_index][:withdrawal] = Money.new(withdrawal_amount)
        result.years[sim_year_index][:ending_wealth] = Money.new(wealth.total.dollars) # TODO: Slow line, do we need to create these Money objects?
      end
      results_for_this_strategy.append(result)
    end
    puts " - #{(Time.now - start_dt).round(3)} s" unless options[:quiet]
    return results_for_this_strategy
  end

  private

  def significant_properties
    # Strip out all comments and descriptions, return a concatenated string of all the properties that meaningfully change the outcome of this strategy
    # TODO: Remove nils? 0s?
    properties = {}
    years_filtered = []
    years.each do |year|
      years_filtered.append(
        year.instance_variables.map do |variable|
          # TODO: Do these need to be sorted?
          next if %i[@life_expectancy @withdrawn_amount].include? variable
          # { variable => year.instance_variable_get(variable) } # This version is useful for debugging
          year.instance_variable_get(variable)
        end
      )
    end
    properties.merge!({ years: years_filtered })
    return properties
  end
end

# A generic strategy for a single year of retirement.  Subclasses for specific strategies implementations.
class YearStrategy
  # TODO: Say which of these are set in .json files vs derived
  @properties_descriptions = {
    age: 'Your age in this year',
    year: 'Which year of retirement this is',
    remaining: 'How many years of retirement are remaining',
    allocation: 'Portfolio allocation as an array of percentages in Stocks, Bonds, Cash order',
    additional_income: 'Total amount of additional income for this year, not implemented yet',
    additional_spend: 'Total amount of additional spending for this year, not implemented yet',
    min_withdrawal: 'The minimum amount to withdrawal, as set for this year in the strategy',
    max_withdrawal: 'The maximum amount to withdrawal, as set for this year in the strategy',
    global_min_withdrawal: 'The global minimum amount to withdrawal, set in options for the entire simulation',
    global_max_withdrawal: 'The global maximum amount to withdrawal, set in options for the entire simulation'
  }
  attr_accessor :strategy_name, :year_num, :age, :years_remaining, :additional_income, :additional_spend, :min_withdrawal, :max_withdrawal, :withdrawn_amount, :global_min_withdrawal, :global_max_withdrawal, :allocation, :repeat_for_years

  def self.get_arg_value(year_hash:, prior_year:, arg_name:, default_values: {}, gradient_for_year: {}, required: true, default: nil)
    # A waterfall of various fallbacks we can use to get the value for this year
    # TODO: Is this the right order of precedence?
    return prior_year.send(arg_name) if year_hash&.[](arg_name) == 'same' && !prior_year.nil?
    return year_hash&.[](arg_name) unless year_hash&.[](arg_name).nil?
    return gradient_for_year&.[](arg_name) unless gradient_for_year&.[](arg_name).nil?
    return prior_year.send(arg_name) unless prior_year.nil?
    return default_values&.[](arg_name) unless default_values&.[](arg_name).nil?
    return default unless default.nil?
    puts "Warning: Cannot find value for #{arg_name}" if required
    return nil
  end

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    @strategy_name = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :strategy_name)
    @year_num = year_num
    @age = age
    @years_remaining = years_remaining
    @global_min_withdrawal = options[:global_min_withdrawal]
    @global_max_withdrawal = options[:global_max_withdrawal]
    @additional_income = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :additional_income, required: false)
    @additional_spend = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :additional_spend, required: false)
    @min_withdrawal = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :min_withdrawal, required: false)
    @max_withdrawal = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :max_withdrawal, required: false)
    @allocation = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :allocation, required: false)
    @repeat_for_years = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :repeat_for_years, required: false)
  end

  def withdrawal(*)
    raise "Method withdrawal not implemented on class `#{self.class}`"
  end

  def friendly_name
    self.class.instance_variable_get('@friendly_name')
  end

  def class_description
    self.class.instance_variable_get('@class_description')
  end

  def properties
    @properties = { name: friendly_name, age: age, year: year_num, remaining: years_remaining, allocation: allocation, additional_income: additional_income, additional_spend: additional_spend, min_withdrawal: min_withdrawal, max_withdrawal: max_withdrawal, global_min_withdrawal: global_min_withdrawal, global_max_withdrawal: global_max_withdrawal, repeat_for_years: repeat_for_years }
  end

  private

  def make_withdrawal(withdrawal_request, wealth)
    withdrawal_request = check_withdrawal_request(wealth, withdrawal_request)
    # TODO: These objects are shared between runs, so should this withdrawn_amount be on the strategy year object?
    self.withdrawn_amount = wealth.withdrawal(withdrawal_request)
    return withdrawn_amount
  end

  def check_withdrawal_request(wealth, withdrawal_request)
    # TODO: Test to make sure these withdrawal limits interact properly
    withdrawal_request = withdrawal_request.clamp(min_withdrawal..max_withdrawal)
    withdrawal_request = withdrawal_request.clamp(global_min_withdrawal..global_max_withdrawal)
    withdrawal_request = withdrawal_request > wealth.total.dollars ? wealth.total.dollars : withdrawal_request
    return withdrawal_request
  end
end

# Specific strategy implementation
class Accumulation < YearStrategy
  @friendly_name = "Accumulation"
  @class_description = "This is just contributing to your portfolio, with no withdrawals."
  @properties_descriptions = { contribution_amount: "How much to contribute this year, in dollars" }
  attr_accessor :contribution_amount

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    @contribution_amount = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :contribution_amount)
  end

  def properties
    super
    @properties.merge({ contribution_amount: contribution_amount })
  end

  def withdrawal(wealth, _prior_year, _results, _simulation_year, _life_expectancy)
    return 0 if contribution_amount <= 0 # Should we allow negative amounts here?
    contributed_amount = wealth.contribute(contribution_amount)
    return contributed_amount
  end
end

# Specific strategy implementation
class ConstantDollar < YearStrategy
  @friendly_name = "Constant Dollar"
  @class_description = "Withdrawal the same number of dollars every year, adjusted for inflation."
  @properties_descriptions = { amount_to_withdrawal: "How much to withdrawal this year, in dollars" }
  attr_accessor :amount_to_withdrawal

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    @amount_to_withdrawal = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :amount_to_withdrawal)
  end

  def properties
    super
    @properties.merge({ amount_to_withdrawal: amount_to_withdrawal })
  end

  def withdrawal(wealth, _prior_year, _results, _simulation_year, _life_expectancy)
    withdrawal_request = amount_to_withdrawal
    return make_withdrawal(withdrawal_request, wealth)
  end
end

# Specific strategy implementation
class ConstantPercentage < YearStrategy
  @friendly_name = "Constant Percentage"
  @class_description = "Withdrawal the same percentage of your total portfolio every year. AKA the 4% rule, although the percentage can be configured."
  @properties_descriptions = { withdrawal_percentage: "Percentage of your total portfolio to withdrawal" }
  attr_accessor :withdrawal_percentage

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    @withdrawal_percentage = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :withdrawal_percentage, default: 0.04) # TODO: Support whole number percentages in the json file, eg 4% vs 0.04
  end

  def properties
    super
    @properties.merge({ withdrawal_percentage: withdrawal_percentage })
  end

  def withdrawal(wealth, _prior_year, _results, _simulation_year, _life_expectancy)
    withdrawal_request = wealth.total.dollars * withdrawal_percentage
    return make_withdrawal(withdrawal_request, wealth)
  end
end

# Specific strategy implementation
class OneOverN < YearStrategy
  @friendly_name = "1/N"
  @class_description = "Withdrawal 1/N of your portfolio, where N is how many years are remaining in your retirement.  For long retirements will start as a low percentage and gradually increase to a very high percentage, reaching 100% in the last year.  Intentionally will end with a $0 portfolio."
  @properties_descriptions = { target_end_portfolio_value: "Desired portfolio at the end of retirement" }
  attr_accessor :target_end_portfolio_value

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    @target_end_portfolio_value = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :target_end_portfolio_value, default: 0)
  end

  def properties
    super
    @properties.merge({ target_end_portfolio_value: target_end_portfolio_value })
  end

  def withdrawal(wealth, _prior_year, _results, _simulation_year, _life_expectancy)
    withdrawal_percentage = find_withdrawal_percentage
    withdrawal_request = wealth.total.dollars * withdrawal_percentage
    return make_withdrawal(withdrawal_request, wealth)
  end

  private

  def find_withdrawal_percentage
    # TODO: Implement target_end_portfolio_value
    return 1.0 / years_remaining
  end
end

# Specific strategy implementation
class VariablePercentageWithdrawal < YearStrategy
  @friendly_name = "Variable Percentage Withdrawal (VPW)"
  @class_description = "Looks at your stocks/bonds ratio and years remaining in retirement to calculate a withdrawal percentage using the PMT formula.  Developed by the Bogleheads community."
  # TODO: Better descriptions
  @properties_descriptions = { stocks_growth_trend: "Expected growth of stocks", bonds_growth_trend: "Expected growth of bonds", future_value: "Roughly the final portfolio value" }
  attr_accessor :stocks_growth_trend, :bonds_growth_trend, :future_value

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    # TODO: Handle all cash portfolio
    # TODO: Create two versions of percent config variables, and allow use of either.  _pct for 4 and _fraction for 0.04
    @bonds_growth_trend = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :bonds_growth_trend, default: 0.019) # TODO: Figure out how to support 1.9 vs 0.019 in the json
    @stocks_growth_trend = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :stocks_growth_trend, default: 0.050)
    @future_value = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :future_value, default: 0)
  end

  def properties
    super
    @properties.merge({ stocks_growth_trend: stocks_growth_trend, bonds_growth_trend: bonds_growth_trend, future_value: future_value })
  end

  def withdrawal(wealth, _prior_year, _results, _simulation_year, _life_expectancy)
    withdrawal_percentage = find_withdrawal_percentage(wealth)
    withdrawal_request = wealth.total.dollars * withdrawal_percentage
    return make_withdrawal(withdrawal_request, wealth)
  end

  private

  def find_rate(wealth)
    return 0 if wealth.total.cents.zero?
    stocks_pct = wealth.find_allocation(:stocks)
    bonds_pct = wealth.find_allocation(:bonds)
    investments_stocks_pct = stocks_pct / (stocks_pct + bonds_pct)
    investments_bonds_pct = bonds_pct / (stocks_pct + bonds_pct)
    return (investments_stocks_pct * stocks_growth_trend) + (investments_bonds_pct * bonds_growth_trend)
  end

  # Several strategies use the PMT formula, but it may be easier to just put the exact version each uses in its own class rather than try to code a generic version
  def pmt(rate, num_payments)
    return rate * (1 + rate)**(num_payments - 1) / ((1 + rate)**num_payments - 1)
  end

  def find_withdrawal_percentage(wealth)
    rate = find_rate(wealth)
    return 0 if rate.zero?
    num_payments = years_remaining
    withdrawal_percentage = pmt(rate, num_payments)
    return withdrawal_percentage
  end
end

# Specific strategy implementation
class DynamicSafeWithdrawalRate < YearStrategy
  @friendly_name = "Dynamic Safe Withdrawal Rate"
  @class_description = "Similar to 1/N, but starts with a low withdrawal percentage that gradually increases.  The percentage is not based on market conditions or portfolio size, just years remaining.  Based on the concept of writing yourself an annuity every year."
  # TODO: Better descriptions
  @properties_descriptions = { roi_assumption: "Assumed growth rate of portfolio", inflation_assumption: "Assumed inflation rate" }
  attr_accessor :roi_assumption, :inflation_assumption

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    @roi_assumption = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :roi_assumption, default: 0.06)
    @inflation_assumption = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :inflation_assumption, default: 0.02)
  end

  def properties
    super
    @properties.merge({ roi_assumption: roi_assumption, inflation_assumption: inflation_assumption })
  end

  def withdrawal(wealth, _prior_year, _results, _simulation_year, _life_expectancy)
    withdrawal_percentage = find_withdrawal_percentage
    withdrawal_request = wealth.total.dollars * withdrawal_percentage
    return make_withdrawal(withdrawal_request, wealth)
  end

  private

  def find_withdrawal_percentage
    withdrawal_percentage = (roi_assumption - inflation_assumption) / (1 - ((1 + inflation_assumption) / (1 + roi_assumption))**years_remaining)
    return withdrawal_percentage
  end
end

# Specific strategy implementation
class Endowment < YearStrategy
  @friendly_name = "Endowment"
  @class_description = "Combines previous year withdrawal with set percentage of portfolio to ensure a gradual progression.  Similar to the Constant Percentage strategy, but averaging that and the prior year.  Both the percentage of this year, and the weighting between current portfolio and the prior year's withdrawal can be configured."
  @properties_descriptions = {
    portfolio_value_percentage: 'Base percentage of portfolio to take, weighted by portfolio_value_weight',
    portfolio_value_weight: "How much of the withdrawal_percentage value to combine with the value from the portfolio value percentage",
    previous_year_weight: 'How much of the previous year withdrawal to combine with the result from the portfolio value calculation'
  }
  attr_accessor :portfolio_value_weight, :portfolio_value_percentage, :previous_year_weight

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    @portfolio_value_percentage = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :portfolio_value_percentage, default: 0.05)
    @previous_year_weight = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :previous_year_weight, default: 0.7)
    @portfolio_value_weight = 1.0 - previous_year_weight
  end

  def properties
    super
    @properties.merge({ portfolio_value_weight: portfolio_value_weight, portfolio_value_percentage: portfolio_value_percentage, previous_year_weight: previous_year_weight })
  end

  def withdrawal(wealth, prior_year, _results, _simulation_year, _life_expectancy)
    withdrawal_request = if prior_year.nil? || prior_year.withdrawn_amount.nil?
                           wealth.total.dollars * portfolio_value_percentage
                         else
                           (portfolio_value_weight * (portfolio_value_percentage * wealth.total.dollars)) + (previous_year_weight * prior_year.withdrawn_amount)
                         end

    return make_withdrawal(withdrawal_request, wealth)
  end
end

# Specific strategy implementation
class GuytonKlinger < YearStrategy
  attr_accessor
  @friendly_name = "Guyton-Klinger"
  @class_description = "Uses three decision rules every year, not implemented yet."
  @properties_descriptions = {}
  # TODO: Implement

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    raise "GuytonKlinger is not implemented"
  end

  def properties
    super
    @properties.merge({})
  end

  def withdrawal(_wealth, _prior_year, _results, _simulation_year, _life_expectancy)
    raise "GuytonKlinger is not implemented"
  end
end

# Specific strategy implementation
class NinityFivePercentRule < YearStrategy
  @friendly_name = "95% Rule"
  @class_description = "Takes the greater of a Constant Percentage of the current portfolio or a set percentage of last year's withdrawal.  Similar to the Constant Percentage strategy, but the year to year withdrawal amount will never drop too much, at the trade off of being slower to respond to market conditions."
  @properties_descriptions = { withdrawal_percentage: 'Base percentage of portfolio to take', prior_year_min_percentage: 'Minimum amount of previous year withdrawal to take' }
  attr_accessor :withdrawal_percentage, :prior_year_min_percentage

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    @withdrawal_percentage = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :withdrawal_percentage, default: 0.04)
    @prior_year_min_percentage = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :prior_year_min_percentage, default: 0.95)
  end

  def properties
    super
    @properties.merge({ withdrawal_percentage: withdrawal_percentage, prior_year_min_percentage: prior_year_min_percentage })
  end

  def withdrawal(wealth, prior_year, _results, _simulation_year, _life_expectancy)
    withdrawal_request = if prior_year.nil? || prior_year.withdrawn_amount.nil?
                           wealth.total.dollars * withdrawal_percentage
                         else
                           # Doesn't match ficalc.app, which seems to adjust for inflation, but should already be dealing with real dollars
                           [(withdrawal_percentage * wealth.total.dollars), (prior_year_min_percentage * prior_year.withdrawn_amount)].max
                         end

    return make_withdrawal(withdrawal_request, wealth)
  end
end

# Specific strategy implementation
class CapeBased < YearStrategy
  @friendly_name = "CAPE Based"
  @class_description = "Uses the CAPE (AKA Shiller P/E), which is essentially a 10 year average of how the stock market is doing, to determine the withdrawal percentage."
  @properties_descriptions = { base_withdrawal_percentage: 'Percentage of portfolio to be added to the amount determined by CAPE multiplier', cape_multiplier: "Multiple this value by 1 over the current year's CAPE" }
  attr_accessor :base_withdrawal_percentage, :cape_multiplier

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    @base_withdrawal_percentage = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :base_withdrawal_percentage, default: 0.01)
    @cape_multiplier = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :cape_multiplier, default: 0.04)
  end

  def properties
    super
    @properties.merge({ base_withdrawal_percentage: base_withdrawal_percentage, cape_multiplier: cape_multiplier })
  end

  def withdrawal(wealth, _prior_year, _results, simulation_year, _life_expectancy)
    withdrawal_percentage = find_withdrawal_percentage(simulation_year)
    withdrawal_request = wealth.total.dollars * withdrawal_percentage
    return make_withdrawal(withdrawal_request, wealth)
  end

  private

  def find_withdrawal_percentage(simulation_year)
    # TODO: What do we do in 1871 when we don't have a CAPE yet?
    if simulation_year[:cape].nil? || simulation_year[:cape] == 'null'
      # puts "Warning no cape for year #{simulation_year[:year]}"
      return base_withdrawal_percentage
    end
    withdrawal_percentage = base_withdrawal_percentage + (cape_multiplier * (1 / simulation_year[:cape]))
    return withdrawal_percentage
  end
end

# Specific strategy implementation
class SensibleWithdrawals < YearStrategy
  @friendly_name = "Sensible Withdrawals"
  @class_description = "Start with a low base withdrawal percentage and in any year in which your portfolio increases in value (after your withdrawals and adjusting for inflation) you take some percentage of the increase.  This means that in 'good' years your potentially will withdrawal a lot more, but in 'bad' years you'll be limited to your base withdrawal rate."
  @properties_descriptions = { base_withdrawal_amount: 'Starting amount to withdrawal', extra_withdrawal_rate: 'In any year where the portfolio increases in value, take this percentage of the increase as an extra bonus to the base withdrawal amount' }
  attr_accessor :withdrawal_percentage, :extra_withdrawal_rate, :base_withdrawal_amount

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    # TODO: Confirm that the base withdrawal is a fixed dollar amount and not a percentage of current portfolio
    # TODO: Should we do base_withdrawal_rate, or base_withdrawal_amount, or both?
    @base_withdrawal_amount = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :base_withdrawal_amount, default: 40_000)
    @extra_withdrawal_rate = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :extra_withdrawal_rate, default: 0.10)
  end

  def properties
    super
    @properties.merge({ withdrawal_percentage: withdrawal_percentage, extra_withdrawal_rate: extra_withdrawal_rate, base_withdrawal_amount: base_withdrawal_amount })
  end

  def withdrawal(wealth, prior_year, results, _simulation_year, _life_expectancy)
    # TODO: Since we're referencing the prior year, do we need to adjust for inflation, or are they all already in real dollars so we don't?
    prior_year_result = results.years[-2] # [-1] is the last year in the array (which is this year), so [-2] is the prior year.  It'll be nil for the first year, which we'll catch below.
    prior_year_gains = prior_year_result[:ending_wealth].dollars - prior_year_result[:starting_wealth].dollars unless prior_year_result.nil? || prior_year_result[:ending_wealth].nil?

    if prior_year.nil? || prior_year.withdrawn_amount.nil?
      withdrawal_request = base_withdrawal_amount
    elsif prior_year_gains.positive?
      # I think ficalc is not correctly accounting for inflation, given 100% cash with 1% saving rate, a 0% base withdrawal and 100% extras withdrawal, every year is about $10k withdrawal, even years with high inflation where 1% would not beat it
      withdrawal_request = base_withdrawal_amount + (prior_year_gains * extra_withdrawal_rate)
    else
      withdrawal_request = base_withdrawal_amount
    end

    return make_withdrawal(withdrawal_request, wealth)
  end
end

# Specific strategy implementation
class HebelerAutopilot1 < YearStrategy
  @friendly_name = "Hebeler Autopilot 1"
  @class_description = "Uses IRS life expectancy tables (usually used for RMD determinations) combined with last year's withdrawal.  The base formula is: 0.5 x (Last year's withdrawal amount x (1 + Inflation %) + Last year's ending balance / RMD)"
  @properties_descriptions = {
    base_withdrawal_percentage: 'Percentage to withdrawal in the first year',
    prior_year_percent: 'What percentage of your prior year withdrawal to combine with the amount calculated for this year',
    life_expectancy_source: 'Source for life expectancy data, IRS 590 tables for various years are available',
    age_adder: 'Add this amount to your current age before looking up life expectancy',
    life_expectancy_adder: 'Add this amount to the life expectancy'
  }
  attr_accessor :base_withdrawal_percentage, :prior_year_percent, :life_expectancy_source, :age_adder, :life_expectancy_adder

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    # TODO: Allow using RMD or years_remaining
    @base_withdrawal_percentage = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :base_withdrawal_percentage, default: 0.04)
    @prior_year_percent = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :prior_year_percent, default: 0.50)
    @life_expectancy_source = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :life_expectancy_source, default: 'irs_590_2024')
    @age_adder = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :age_adder, default: 0)
    @life_expectancy_adder = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :life_expectancy_adder, default: 0)
  end

  def properties
    super
    @properties.merge({ base_withdrawal_percentage: base_withdrawal_percentage, prior_year_percent: prior_year_percent, life_expectancy_source: life_expectancy_source, age_adder: age_adder, life_expectancy_adder: life_expectancy_adder })
  end

  def withdrawal(wealth, prior_year, _results, _simulation_year, life_expectancy)
    # 0.5 x (Last year's withdrawal amount x (1 + Inflation %) + Last year's ending balance / RMD)

    if prior_year.nil? || prior_year.withdrawn_amount.nil?
      withdrawal_request = wealth.total.dollars * base_withdrawal_percentage
    else
      withdrawal_request = (prior_year_percent * prior_year.withdrawn_amount) + ((1 - prior_year_percent) * wealth.total.dollars / life_expectancy.for_age(age, life_expectancy_source))
    end

    return make_withdrawal(withdrawal_request, wealth)
  end
end

# Specific strategy implementation
class HebelerAutopilot2 < YearStrategy
  @friendly_name = "Hebeler Autopilot 2"
  @class_description = "Similar to Hebeler Autopilot 1, except instead of just taking portfolio / RMD, the RMD (ie, life expectancy) is used in the PMT formula.  The result is combined with the previous year as in HA 1."
  @properties_descriptions = {
    base_withdrawal_percentage: 'Percentage to withdrawal in the first year',
    prior_year_percent: 'What percentage of your prior year withdrawal to combine with the amount calculated for this year',
    life_expectancy_source: 'Source for life expectancy data, IRS 590 tables for various years are available',
    age_adder: 'Add this amount to your current age before looking up life expectancy',
    life_expectancy_adder: 'Add this amount to the life expectancy',
    assumed_annual_rate: 'Rate used in the PMT calculation'
  }
  attr_accessor :base_withdrawal_percentage, :prior_year_percent, :assumed_annual_rate, :life_expectancy_source, :age_adder, :life_expectancy_adder

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    # TODO: Allow using RMD or years_remaining
    @base_withdrawal_percentage = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :base_withdrawal_percentage, default: 0.04)
    @prior_year_percent = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :prior_year_percent, default: 0.50)
    @assumed_annual_rate = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :assumed_annual_rate, default: 0.025)
    @life_expectancy_source = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :life_expectancy_source, default: 'irs_590_2024')
    @age_adder = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :age_adder, default: 0)
    @life_expectancy_adder = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :life_expectancy_adder, default: 0)
  end

  def properties
    super
    @properties.merge({ base_withdrawal_percentage: base_withdrawal_percentage, prior_year_percent: prior_year_percent, life_expectancy_source: life_expectancy_source, age_adder: age_adder, life_expectancy_adder: life_expectancy_adder, assumed_annual_rate: assumed_annual_rate })
  end

  def pmt(assumed_annual_rate, remaining_years, wealth)
    return wealth * (assumed_annual_rate * (1 + assumed_annual_rate)**remaining_years / ((1 + assumed_annual_rate)**remaining_years - 1))
  end

  def withdrawal(wealth, prior_year, _results, _simulation_year, life_expectancy)
    life_expectancy_number = life_expectancy.for_age(age + age_adder, life_expectancy_source) + life_expectancy_adder
    if prior_year.nil? || prior_year.withdrawn_amount.nil?
      withdrawal_request = wealth.total.dollars * base_withdrawal_percentage
    else
      prior_year_portion = prior_year_percent * prior_year.withdrawn_amount
      current_year_portion = (1 - prior_year_percent) * pmt(assumed_annual_rate, life_expectancy_number, wealth.total.dollars)
      withdrawal_request = prior_year_portion + current_year_portion
    end

    return make_withdrawal(withdrawal_request, wealth)
  end
end

# Specific strategy implementation
class VanguardDynamicSpending < YearStrategy
  @friendly_name = "Vanguard Dynamic Spending"
  @class_description = "Developed by Vanguard, this is essentially the Constant Percentage strategy with guardrails to ensure the year to year withdrawal never changes by too much.  Similar to the 95% rule."
  @properties_descriptions = { base_withdrawal_percentage: 'Base percentage of portfolio to take', max_withdrawal_decrease_percentage: 'Maximum decrease in withdrawal amount from previous year', max_withdrawal_increase_percentage: 'Maximum increase in withdrawal amount from previous year' }
  attr_accessor :base_withdrawal_percentage, :max_withdrawal_decrease_percentage, :max_withdrawal_increase_percentage

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    @base_withdrawal_percentage = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :base_withdrawal_percentage, default: 0.04)
    @max_withdrawal_decrease_percentage = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :max_withdrawal_decrease_percentage, default: 0.025)
    @max_withdrawal_increase_percentage = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :max_withdrawal_increase_percentage, default: 0.05)
  end

  def properties
    super
    @properties.merge({ base_withdrawal_percentage: base_withdrawal_percentage, max_withdrawal_decrease_percentage: max_withdrawal_decrease_percentage, max_withdrawal_increase_percentage: max_withdrawal_increase_percentage })
  end

  def withdrawal(wealth, prior_year, _results, _simulation_year, _life_expectancy)
    potential_withdrawal_request = wealth.total.dollars * base_withdrawal_percentage

    if prior_year.nil? || prior_year.withdrawn_amount.nil?
      withdrawal_request = potential_withdrawal_request
    else
      min_allowed_withdrawal_amount = prior_year.withdrawn_amount * (1 - max_withdrawal_decrease_percentage)
      max_allowed_withdrawal_amount = prior_year.withdrawn_amount * (1 + max_withdrawal_increase_percentage)
      withdrawal_request = potential_withdrawal_request.clamp(min_allowed_withdrawal_amount..max_allowed_withdrawal_amount)
    end

    return make_withdrawal(withdrawal_request, wealth)
  end
end

# Specific strategy implementation
class SimpleDynamicPercentage < YearStrategy
  @friendly_name = "Simple Dynamic Percentage"
  @class_description = "Compare portfolio to starting portfolio value and take either a high or low percentage depending on if it is below or above some multiplier of original value."
  @properties_descriptions = {
    low_withdrawal_percentage: 'The percentage to take when your current portfolio value does not meet the threshold',
    high_withdrawal_percentage: 'The percentage to take when your current portfolio value does meet the threshold',
    portfolio_threshold: 'The multiplier on your starting portfolio value to decide between the low and high percentages'
  }
  attr_accessor :low_withdrawal_percentage, :high_withdrawal_percentage, :portfolio_threshold

  def initialize(year_hash:, year_num:, age:, years_remaining:, options:, default_values: {}, gradient_for_year: {}, prior_year: nil)
    super
    @low_withdrawal_percentage = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :low_withdrawal_percentage, default: 0.03)
    @high_withdrawal_percentage = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :high_withdrawal_percentage, default: 0.04)
    @portfolio_threshold = self.class.get_arg_value(year_hash: year_hash, prior_year: prior_year, default_values: default_values, gradient_for_year: gradient_for_year, arg_name: :portfolio_threshold, default: 1.0)
  end

  def properties
    super
    @properties.merge({ low_withdrawal_percentage: low_withdrawal_percentage, high_withdrawal_percentage: high_withdrawal_percentage, portfolio_threshold: portfolio_threshold })
  end

  def withdrawal(wealth, _prior_year, results, _simulation_year, _life_expectancy)
    starting_portfolio_value = results.years[0][:starting_wealth].dollars
    if wealth.total.dollars > (starting_portfolio_value * portfolio_threshold)
      withdrawal_request = wealth.total.dollars * high_withdrawal_percentage
    else
      withdrawal_request = wealth.total.dollars * low_withdrawal_percentage
    end
    return make_withdrawal(withdrawal_request, wealth)
  end
end

### To add a new strategy ###
# Create a class that inherits from YearStrategy.  Look to ConstantPercentage or ConstantPercentage as a simple example.  Add a mapping in strategy_class_mapping to the string that will be used by the user.
# Include any specific variables for that strategy in properties_descriptions, attr_accessor, then in initialize use self.class.get_arg_value if it's a value that will be configured by the user, or set it via a different way if not.
# Do @properties.merge on any specific variables
# def withdrawal is where you define the actual strategy
# Implement some calculation to find withdrawal_request, and then do return make_withdrawal(withdrawal_request, wealth)

# The menu used at the end of the simulation for displaying results
class Menu
  include TextHelper
  attr_accessor :current_menu, :results, :historical_years, :current_strategy_hash, :current_run_number

  def initialize(results, historical_years)
    require 'io/console'
    @results = results
    @historical_years = historical_years
    # TODO: Show historical_years in some way, or export to file
  end

  def current_strategy_results
    return nil if current_strategy_hash.nil?
    return results.strategy_results[current_strategy_hash]
  end

  def display_menu(menu_options)
    puts format_list(menu_options.transform_values { |v| v[:message] })
  end

  def generic_menu(menu_options)
    char = nil
    loop do
      display_menu(menu_options)
      char = $stdin.getch
      exit if char == "\u0003"
      return if char == 'x'
      return menu_options[char.to_sym][:method] unless menu_options[char.to_sym].nil?
    end
  end

  def main_menu
    puts "\nResults Viewer - Main Menu\n"

    # TODO: Export results, which results (all, 1 strat all runs, 1 run all strats, 1 run 1 strat), what level of detail (1-3), how many files (one for each detail level?)
    this_menu = { s: { message: 'Strategy details', method: 'strategy_details' } }
    @current_menu = generic_menu(this_menu)
    return if current_menu.nil?
    public_send(current_menu)
  end

  def strategy_details
    this_menu = { d: { message: 'Details for one strategy', method: 'details_for_one_strategy' }, r: { message: 'Results for one strategy', method: 'results_for_one_strategy' } }
    @current_menu = generic_menu(this_menu)
    return if current_menu.nil?
    public_send(current_menu)
  end

  def choose_strategy
    results.strategy_results.each do |strategy_hash, strategy_result|
      strategy = strategy_result[:strategy]
      puts "#{format('%2d', strategy.strategy_num)} #{strategy_hash} #{strategy.short_name}"
    end

    loop do
      puts "Enter strategy num or hash"
      strategy_choice = gets.chomp
      if strategy_choice.length == 10
        @current_strategy_hash = strategy_choice
        return current_strategy_results
        # TODO: Are we showing 0 indexed arrays to user?
      elsif strategy_choice.to_i >= 0
        @current_strategy_hash = results.strategy_results.to_a[strategy_choice.to_i][0]
        return current_strategy_results
      else
        puts "Invalid strategy"
      end
    end
  end

  def choose_run
    loop do
      puts "Enter run number"
      run_choice = gets.chomp
      if run_choice.to_i >= 0
        @current_run_number = run_choice.to_i
        return
      else
        puts "Invalid run"
      end
    end
  end

  def details_for_one_strategy
    result = choose_strategy
    puts "\n"
    puts "Strategy Short Name: #{result[:strategy].short_name}"
    puts "Strategy Description: #{result[:strategy].description}"
    puts "Strategy Hash: #{result[:strategy].strategy_hash}"
    puts "Strategy File: #{result[:strategy].file_to_load}"
    puts "Strategy Composition: #{result[:strategy].display_strategy_names}"
    puts "Strategy Number: #{result[:strategy].strategy_num}"
    result[:strategy].display_all_strategy_years
    # TODO: Options
    strategy_details
  end

  def results_for_one_strategy
    result = choose_strategy
    puts "Strategy Short Name: #{result[:strategy].short_name}"
    results.display_runs(strategy_hash: result[:strategy].strategy_hash, show_index: true)

    this_menu = { a: { message: 'See details for another strategy', method: 'strategy_details' }, r: { message: 'Results for one run in this strategy', method: 'results_for_one_run' } }
    @current_menu = generic_menu(this_menu)
    return if current_menu.nil?
    public_send(current_menu)
  end

  def results_for_one_run
    choose_run
    puts "Showing details of run ##{current_run_number}"
    current_strategy_results[:run_results][current_run_number].display_all_years(message: " - Strategy #{current_strategy_results[:strategy].strategy_num} #{current_strategy_hash} #{current_strategy_results[:strategy].short_name}", show_returns: true)

    this_menu = { a: { message: 'See details for another strategy', method: 'strategy_details' }, r: { message: 'Results for a different run in this strategy', method: 'results_for_one_run' }, s: { message: 'Results for this same run in a different strategy', method: 'change_strategy_show_run' } }
    @current_menu = generic_menu(this_menu)
    return if current_menu.nil?
    public_send(current_menu)
  end

  def change_strategy_show_run
    choose_strategy
    current_strategy_results[:run_results][current_run_number].display_all_years(message: " - Strategy #{current_strategy_results[:strategy].strategy_num} #{current_strategy_hash} #{current_strategy_results[:strategy].short_name}", show_returns: true)

    this_menu = { a: { message: 'See details for another strategy', method: 'strategy_details' }, r: { message: 'Results for a different run in this strategy', method: 'results_for_one_run' }, s: { message: 'Results for this same run in a different strategy', method: 'change_strategy_show_run' } }
    @current_menu = generic_menu(this_menu)
    return if current_menu.nil?
    public_send(current_menu)
  end
end
