# frozen_string_literal: true

require_relative "test_helper"
require "rubygems/commands/spin_command"

class SpinCommandTest < Minitest::Test
  def test_flags_after_double_dash_go_to_spinel
    cmd = Gem::Commands::SpinCommand.new
    cmd.handle_options(%w[greet 1.0 -- -O 0 --jobs=2])
    assert_equal %w[greet 1.0], cmd.options[:args]
    assert_equal %w[-O 0 --jobs=2], cmd.spinel_flags
  end

  def test_no_double_dash_means_no_flags
    cmd = Gem::Commands::SpinCommand.new
    cmd.handle_options(%w[greet])
    assert_equal %w[greet], cmd.options[:args]
    assert_equal [], cmd.spinel_flags
  end
end
