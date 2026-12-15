# frozen_string_literal: true

require_relative "test_helper"

class SpinTest < Minitest::Test
  def setup
    skip("no spinel compiler") unless (Gem::Spinel.compiler rescue nil)
  end

  def test_native_binary_replaces_wrapper
    with_gem_home do |home|
      install_fixture("shout", home)
      greet = install_fixture("greet", home)
      results = Gem::Spinel.spin(greet)
      assert results.all?(&:ok), results.map(&:output).join
      bin = File.join(home, "bin", "greet")
      refute_equal "#!", File.binread(bin, 2)
      assert_equal "HELLO THERE!\n", `#{bin} there`
      assert_equal %({"name":"world"}\n), `#{File.join(home, "bin", "greet-json")}`
    end
  end

  def test_failed_compile_leaves_wrapper
    with_gem_home do |home|
      broken = install_fixture("broken", home)
      bin = File.join(home, "bin", "broken")
      before = File.read(bin)
      r = Gem::Spinel.spin(broken).first
      refute r.ok
      assert_match(/no_such_feature_xyz/, r.output)
      assert_equal before, File.read(bin)
    end
  end

  def test_extensions_are_refused
    with_gem_home do |home|
      spec = install_fixture("withext", home)
      e = assert_raises(Gem::Spinel::Error) { Gem::Spinel.spin(spec) }
      assert_match(/C extensions/, e.message)
    end
  end
end
