# frozen_string_literal: true

require_relative "test_helper"
require "rubygems/commands/spin_command"

class SpinCommandTest < Minitest::Test
  def test_build_args_are_the_spinel_flags
    cmd = Gem::Commands::SpinCommand.new
    cmd.handle_options(%w[greet 1.0])
    cmd.options[:build_args] = %w[-O 0 --jobs=2]
    assert_equal %w[greet 1.0], cmd.options[:args]
    assert_equal %w[-O 0 --jobs=2], cmd.spinel_flags
  end

  def test_no_build_args_means_no_flags
    cmd = Gem::Commands::SpinCommand.new
    cmd.handle_options(%w[greet])
    assert_equal [], cmd.spinel_flags
  end
end
