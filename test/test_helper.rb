# frozen_string_literal: true

require "minitest/autorun"
require "minitest/reporters"

Minitest::Reporters.use!
Warning[:deprecated] = true

puts "Running tests with version #{RUBY_DESCRIPTION}"
