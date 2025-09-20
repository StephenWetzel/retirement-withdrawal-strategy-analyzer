# frozen_string_literal: true

require_relative 'test_helper'
require_relative "../classes"
# rubocop:disable Style/NumericLiterals

# Empty shell class to inherit the ArrayStats methods
class ArrayStatsClass
  using ArrayStats
  def initialize(test_array)
    @test_array = test_array
  end

  def find_median
    return @test_array.median
  end

  def find_mean
    return @test_array.mean
  end
end

# Test the ArrayStats module
class TestArrayStats < Minitest::Test
  def test_that_median_works
    assert_equal 1, ArrayStatsClass.new([1]).find_median
    assert_equal 50.5, ArrayStatsClass.new([1, 100]).find_median
    assert_equal 5, ArrayStatsClass.new([1, 5, 9000]).find_median
    assert_equal 0, ArrayStatsClass.new([0, 0, 99999]).find_median
    assert_equal 0.5, ArrayStatsClass.new([0, 0, 1, 1]).find_median
    assert_equal 0, ArrayStatsClass.new([-99999, 99999]).find_median
    assert_equal(-100, ArrayStatsClass.new([-1000, -100, -10]).find_median)
    assert_equal 25.5, ArrayStatsClass.new([48, 319, -4858568, 3, 999999999, -1]).find_median
  end

  def test_that_mean_works
    assert_equal 1, ArrayStatsClass.new([1]).find_mean
    assert_equal 50.5, ArrayStatsClass.new([1, 100]).find_mean
    assert_equal 3002, ArrayStatsClass.new([1, 5, 9000]).find_mean
    assert_equal 33333, ArrayStatsClass.new([0, 0, 99999]).find_mean
    assert_equal 0.5, ArrayStatsClass.new([0, 0, 1, 1]).find_mean
    assert_equal 0, ArrayStatsClass.new([-99999, 99999]).find_mean
    assert_equal(-370, ArrayStatsClass.new([-1000, -100, -10]).find_mean)
    assert_in_delta 165856966.666667, ArrayStatsClass.new([48, 319, -4858568, 3, 999999999, -1]).find_mean, 0.001
  end
end

# TODO: Test StringColors?

# Test TextHelper
class TestTextHelper < Minitest::Test
  include TextHelper

  def test_find_format_string
    assert_equal '%3s', find_format_string('abc')
    assert_equal '%0s', find_format_string('')
    assert_equal '%10s', find_format_string('1234567890')
    assert_equal '%13s', find_format_string('$-12345.67890')
  end

  def test_find_format_string_for_dollars
    assert_equal '%5s', find_format_string_for_dollars(0)
    assert_equal '%7s', find_format_string_for_dollars(100)
    assert_equal '%9s', find_format_string_for_dollars(1000)
    assert_equal '%10s', find_format_string_for_dollars(-1000)
    assert_equal '%20s', find_format_string_for_dollars(-383742728482)
  end
end

# rubocop:enable Style/NumericLiterals
