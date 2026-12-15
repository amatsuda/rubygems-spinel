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
def test_symlinked_wrapper_is_replaced_not_written_through
  with_gem_home do |home|
    install_fixture("shout", home)
    greet = install_fixture("greet", home)
    bin = File.join(home, "bin", "greet")
    source = greet.bin_file("greet")
    before = File.read(source)
    File.delete(bin)
    File.symlink(source, bin)
    assert Gem::Spinel.spin(greet).first.ok
    refute File.symlink?(bin)
    assert_equal before, File.read(source)
    assert_equal "HELLO WORLD!\n", `#{bin}`
  end
end

def test_missing_wrapper_is_a_failure_not_a_new_file
  with_gem_home do |home|
    install_fixture("shout", home)
    greet = install_fixture("greet", home)
    File.delete(File.join(home, "bin", "greet-json"))
    results = Gem::Spinel.spin(greet)
    json = results.find { |r| r.exe == "greet-json" }
    refute json.ok
    assert_match(/no wrapper at .*greet-json/, json.output)
    refute File.exist?(File.join(home, "bin", "greet-json"))
    assert results.find { |r| r.exe == "greet" }.ok
  end
end

def test_bindir_and_name_format_are_honoured
  with_gem_home do |home|
    install_fixture("shout", home)
    greet = install_fixture("greet", home)
    other = File.join(home, "otherbin")
    FileUtils.mkdir_p(other)
    File.write(File.join(other, "greet4"), "#!/bin/sh\necho wrapper\n")
    results = Gem::Spinel.spin(greet, bindir: other, name: ->(exe) { "#{exe}4" })
    r = results.find { |x| x.exe == "greet" }
    assert r.ok, r.output
    assert_equal File.join(other, "greet4"), r.path
    assert_equal "HELLO WORLD!\n", `#{File.join(other, "greet4")}`
    assert_equal "#!", File.binread(File.join(home, "bin", "greet"), 2)
  end
end
end
