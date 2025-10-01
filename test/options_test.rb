# frozen_string_literal: true

# rubocop:disable Style/NumericLiterals

# Test the options class
class OptionsTest < Minitest::Test
  def setup
    @original_argv = ARGV.clone
    ARGV.clear
    ARGV << '--quiet' # Default to quiet for tests so we're not getting flooded with logs
  end

  def teardown
    ARGV.replace(@original_argv)
  end

  def test_default_values_no_json_file
    options = Options.new('non_existent_defaults.json').options
    assert_equal 60, options[:age_at_start]
    assert_equal 30, options[:years_to_simulate]
    assert_equal 1_000_000, options[:starting_wealth]
    assert_equal [80, 15, 5], options[:allocation]
  end

  def test_defaults_json_overrides_class_defaults
    json_data = {
      age_at_start: 65,
      starting_wealth: 1234567890,
      allocation: [60, 30, 10]
    }.to_json

    test_class = Class.new(Options) do
      define_method(:defaults_file) { json_data }
    end

    options = test_class.new.options
    assert_equal 65, options[:age_at_start]
    assert_equal 1234567890, options[:starting_wealth]
    assert_equal [60, 30, 10], options[:allocation]
    assert_equal 30, options[:years_to_simulate]
  end

  def test_parsing_command_line_arguments
    ARGV.concat(
      [
        '-a', '65',
        '-y', '25',
        '-w', '1500000',
        '--allocation', '70,20,10',
        '--results_detail_level', '2'
      ]
    )

    options = Options.new('non_existent_defaults.json').options
    assert_equal 65, options[:age_at_start]
    assert_equal 25, options[:years_to_simulate]
    assert_equal 1_500_000, options[:starting_wealth]
    assert_equal [70.0, 20.0, 10.0], options[:allocation]
    assert_equal 2, options[:results_detail_level]
  end

  def test_allocation_sum_validation
    ARGV.concat(['--allocation', '50,30,10'])
    error = assert_raises(RuntimeError) { Options.new('non_existent_defaults.json') }
    assert_match(/Allocation must add up to 100%/, error.message)

    ARGV.clear
    ARGV.concat(['--allocation', '70,20,10', '-q'])
    options = Options.new('non_existent_defaults.json').options
    assert_equal [70.0, 20.0, 10.0], options[:allocation]
  end

  def test_min_max_validations
    ARGV.concat(['--age_at_start', '-1', '-q'])
    error = assert_raises(RuntimeError) { Options.new('non_existent_defaults.json') }
    assert_match(/must be greater than or equal to 0/, error.message)
    ARGV.clear

    ARGV.concat(['--years_to_simulate', '-1', '-q'])
    error = assert_raises(RuntimeError) { Options.new('non_existent_defaults.json') }
    assert_match(/must be greater than or equal to 0/, error.message)
    ARGV.clear

    ARGV.concat(['--starting_wealth', '-1', '-q'])
    error = assert_raises(RuntimeError) { Options.new('non_existent_defaults.json') }
    assert_match(/must be greater than or equal to 0/, error.message)
    ARGV.clear

    ARGV.concat(['--results_detail_level', '4', '-q'])
    error = assert_raises(RuntimeError) { Options.new('non_existent_defaults.json') }
    assert_match(/must be less than or equal to 3/, error.message)
    ARGV.clear
  end

  def test_file_validation_passes_with_mock
    test_class = Class.new(Options) do
      def test_file(_key, _rule)
        false
      end
    end

    ARGV.concat(
      [
        '--historical_market_data_filename', 'data.csv',
        '--strategy_path', 'strategies/'
      ]
    )

    options = test_class.new.options
    assert_equal 'data.csv', options[:historical_market_data_filename]
    assert_equal 'strategies/', options[:strategy_path]
  end

  def test_file_validation_fails_for_missing_files
    test_class = Class.new(Options) do
      def test_file(key, _rule)
        key == :historical_market_data_filename
      end
    end

    ARGV.concat(['--historical_market_data_filename', 'missing.csv'])

    error = assert_raises(RuntimeError) do
      test_class.new
    end
    assert_match(/File or Folder does not exist/, error.message)
  end

  def test_quiet_mode_suppresses_output
    ARGV << '--quiet'
    output = capture_io { Options.new('non_existent_defaults.json') }.first
    assert_empty output
  end

  def test_no_cents_sets_money_display
    original_display = Money.display_cents

    ARGV << '--no_cents'
    capture_io { Options.new('non_existent_defaults.json') }
    assert_equal false, Money.display_cents
  ensure
    Money.display_cents = original_display
  end

  def test_seed_behavior
    ARGV.concat(['--quiet'])
    seed_1 = Options.new('non_existent_defaults.json').options[:seed]
    ARGV.concat(['--quiet'])
    seed_2 = Options.new('non_existent_defaults.json').options[:seed]
    refute_equal seed_1, seed_2

    ARGV.concat(['--seed', '12345', '--quiet'])
    options = Options.new('non_existent_defaults.json')
    assert_equal 12345, options.options[:seed]
  end
end

# rubocop:enable Style/NumericLiterals
