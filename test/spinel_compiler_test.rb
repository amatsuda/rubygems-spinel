# frozen_string_literal: true

require_relative "test_helper"

class SpinelCompilerTest < Minitest::Test
  def test_env_var_wins
    with_env("SPINEL" => __FILE__) { assert_equal __FILE__, Gem::Spinel.compiler }
  end

  def test_env_var_that_is_not_a_file_is_an_error
    with_env("SPINEL" => "/nonexistent/spinel") do
      e = assert_raises(Gem::Spinel::Error) { Gem::Spinel.compiler }
      assert_match(/SPINEL/, e.message)
    end
  end

  def test_path_search_when_unset
    with_env("SPINEL" => nil, "PATH" => "/nonexistent") do
      e = assert_raises(Gem::Spinel::Error) { Gem::Spinel.compiler }
      assert_match(/spinel.*PATH/, e.message)
    end
  end
end
