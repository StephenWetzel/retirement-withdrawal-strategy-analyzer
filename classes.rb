# frozen_string_literal: true

# require 'date'
require 'json'
require 'optparse'
require 'csv'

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
    "$#{format('%.2f', dollars).reverse.gsub(/(\d{3})(?=\d)/, '\\1,').reverse}"
  end
end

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

  def simulate_returns(returns, cash_percentage = 1.5)
    # starting_wealth = clone
    # puts "starting wealth: #{starting_wealth}"
    # <CSV::Row year:2016 stock_real_return:0.0944563173735895 bonds_real_return:-0.03258893833814591 inflation_rate:0.02074622132966919>

    cash_rate = cash_percentage / 100.0
    stocks.cents = (stocks.cents * returns[:stock_real_return]) + stocks.cents
    bonds.cents  = (bonds.cents * returns[:bonds_real_return]) + bonds.cents
    cash.cents   = (cash.cents / (1 + returns[:inflation_rate]) * (1 + cash_rate))
    recalc_total
    # puts "ending wealth    #{self}"
  end

  def rebalance(allocation)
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
    # puts "total.cents: #{total.cents}, stocks.cents: #{stocks.cents}, withdrawn_stocks_cents: #{withdrawn_stocks_cents}, amount: #{amount}"
    stocks.cents -= withdrawn_stocks_cents
    bonds.cents -= withdrawn_bonds_cents
    cash.cents -= withdrawn_cash_cents
    # puts "withdrawn_stocks_cents: #{withdrawn_stocks_cents}, withdrawn_bonds_cents: #{withdrawn_bonds_cents}, withdrawn_cash_cents: #{withdrawn_cash_cents}"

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
    # puts "total.cents: #{total.cents}, stocks.cents: #{stocks.cents}, contributed_stocks_cents: #{contributed_stocks_cents}, amount: #{amount}"
    stocks.cents += contributed_stocks_cents
    bonds.cents += contributed_bonds_cents
    cash.cents += contributed_cash_cents

    contributed_total_cents = contributed_stocks_cents + contributed_bonds_cents + contributed_cash_cents
    contributed_total_dollars = (contributed_total_cents / 100.0).round(2)
    # puts "contributed_stocks_cents: #{contributed_stocks_cents}, contributed_bonds_cents: #{contributed_bonds_cents}, contributed_cash_cents: #{contributed_cash_cents}, contributed_total_cents: #{contributed_total_cents}"
    raise "Contributed amount #{contributed_total_dollars} does not match requested amount #{amount}" if contributed_total_dollars != amount
    recalc_total
    return contributed_total_dollars
  end
end

# Strategies, create child classes for specific strategies
class Strategy
  attr_accessor :years, :description

  def initialize(json)
    strat = JSON.parse(json, symbolize_names: true)
    @years = self.class.convert_years(strat[:years])
    @description = strat[:description]
  end

  def get_year(year_num)
    # TODO: Replace 'same' values with last actual value, on file load
    return @years.last if year_num > @years.count
    return @years[year_num - 1]
  end

  private

  def self.get_strategy_class(strategy_name)
    strategy_class_mapping = {
      accumulation: Accumulation,
      constant_dollar: ConstantDollar,
      constant_percentage: ConstantPercentage,
      hebeler_autopilot2: HebelerAutopilot2
    }
    strategy_class = strategy_class_mapping[strategy_name.to_sym]
    # TODO: Support 'same' as a strategy_name
    raise "Unknown strategy `#{strategy_name}`" if strategy_class.nil?
    return strategy_class
  end

  def self.convert_years(year_hashes)
    # Loop over year_hashes array and convert them to the appropriate classes, as well as fill in blanks
    year_objs = []
    prior_year = nil
    year_hashes.each do |year_hash|
      year_obj = get_strategy_class(year_hash[:strategy]).new(year_hash, prior_year)
      # puts "year_obj: #{year_obj.inspect}"
      year_objs.append(year_obj)
      prior_year = year_obj
    end
    return year_objs
  end
end

class YearStrategy
  attr_accessor :strategy, :additional_income, :additional_spend, :min_withdrawal, :max_withdrawal

  def self.get_arg_value(year_hash, prior_year, arg_name, required = true)
    # TODO: Is prior_year a hash or an object?
    return prior_year.send(arg_name) if year_hash[arg_name] == 'same' && !prior_year.nil?
    return year_hash[arg_name] unless year_hash[arg_name].nil?
    return prior_year.send(arg_name) unless prior_year.nil?

    puts "Warning: Cannot find value for #{arg_name}" if required
    return nil
  end

  def initialize(year_hash, prior_year = nil)
    @strategy = self.class.get_arg_value(year_hash, prior_year, :strategy)
    @additional_income = self.class.get_arg_value(year_hash, prior_year, :additional_income, false)
    @additional_spend = self.class.get_arg_value(year_hash, prior_year, :additional_spend, false)
    @min_withdrawal = self.class.get_arg_value(year_hash, prior_year, :min_withdrawal, false)
    @max_withdrawal = self.class.get_arg_value(year_hash, prior_year, :max_withdrawal, false)
  end

  def check_withdrawal_request(wealth, withdrawal_request)
    withdrawal_request = withdrawal_request.clamp(min_withdrawal..max_withdrawal)
    withdrawal_request = withdrawal_request > wealth.total.dollars ? wealth.total.dollars : withdrawal_request
    return withdrawal_request
  end

  def withdrawal(*)
    # TODO: Should we have a base method in the base class with common stuff like checking if we have enough to withdrawal?
    raise "Method withdrawal not implemented on class `#{self.class}`"
  end
end

class Accumulation < YearStrategy
  attr_accessor :contribution_amount

  def initialize(year_hash, prior_year = nil)
    super(year_hash)
    @contribution_amount = self.class.get_arg_value(year_hash, prior_year, :contribution_amount)
  end

  def withdrawal(wealth)
    return 0 if contribution_amount <= 0 # Should we allow negative amounts here?
    contributed_amount = wealth.contribute(contribution_amount)
    # puts "Contributing #{contributed_amount}"
    return contributed_amount
  end
end

class ConstantDollar < YearStrategy
  attr_accessor :withdrawal_amount

  def initialize(year_hash, prior_year = nil)
    super(year_hash)
    @withdrawal_amount = self.class.get_arg_value(year_hash, prior_year, :withdrawal_amount)
  end

  def withdrawal(wealth)
    withdrawal_request = check_withdrawal_request(wealth, withdrawal_amount)
    withdrawn_amount = wealth.withdrawal(withdrawal_request)
    # puts "Withdrawing #{withdrawn_amount}"
    return withdrawn_amount
  end
end

class ConstantPercentage < YearStrategy
  attr_accessor :withdrawal_percentage

  def initialize(year_hash, prior_year = nil)
    super(year_hash)
    @withdrawal_percentage = self.class.get_arg_value(year_hash, prior_year, :withdrawal_percentage)
  end

  def withdrawal(wealth)
    withdrawal_request = wealth.total.dollars * withdrawal_percentage / 100.0
    withdrawal_request = check_withdrawal_request(wealth, withdrawal_request)
    withdrawn_amount = wealth.withdrawal(withdrawal_request)
    # puts "Withdrawing #{withdrawn_amount}"
    return withdrawn_amount
  end
end

class HebelerAutopilot2 < YearStrategy
  attr_accessor :first_year_withdrawal_percent, :prior_year_percent

  def initialize(year_hash, prior_year = nil)
    super(year_hash)
    @first_year_withdrawal_percent = self.class.get_arg_value(year_hash, prior_year, :first_year_withdrawal_percent)
    @prior_year_percent = self.class.get_arg_value(year_hash, prior_year, :prior_year_percent)
  end
end
