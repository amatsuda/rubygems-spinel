# frozen_string_literal: true

require_relative "test_helper"

class InstallHookTest < Minitest::Test
  def install_fixtures(home, env)
    shout = build_fixture("shout", home)
    greet = build_fixture("greet", home)
    gem("install", "--local", "--no-document", shout, greet, home: home, env: env)
  end

  def test_install_with_spin_true_produces_native_binary
    skip("no spinel compiler") unless (Gem::Spinel.compiler rescue nil)
    with_gem_home do |home|
      out, st = install_fixtures(home, "GEMRC" => gemrc(home, "spin_on_install: true\n"))
      assert st.success?, out
      assert_match(%r{spin: greet -> .*/bin/greet}, out)
      refute_equal "#!", File.binread(File.join(home, "bin", "greet"), 2)
      assert_equal "HELLO WORLD!\n", `#{home}/bin/greet`
    end
  end

  def test_install_without_opt_in_keeps_wrapper
    with_gem_home do |home|
      out, st = install_fixtures(home, {})
      assert st.success?, out
      refute_match(/spin:/, out)
      assert_equal "#!", File.binread(File.join(home, "bin", "greet"), 2)
    end
  end

  def test_missing_compiler_warns_but_installs
    with_gem_home do |home|
      env = { "GEMRC" => gemrc(home, "spin_on_install: true\n"), "SPINEL" => "/nonexistent/spinel" }
      out, st = install_fixtures(home, env)
      assert st.success?, out
      assert_match(%r{spin: SPINEL=/nonexistent/spinel is not an executable}, out)
      assert_equal "#!", File.binread(File.join(home, "bin", "greet"), 2)
    end
  end

  def test_failed_compile_warns_but_installs
    skip("no spinel compiler") unless (Gem::Spinel.compiler rescue nil)
    with_gem_home do |home|
      broken = build_fixture("broken", home)
      out, st = gem("install", "--local", "--no-document", broken,
                    home: home, env: { "GEMRC" => gemrc(home, "spin_on_install: true\n") })
      assert st.success?, out
      assert_match(/spin: broken failed/, out)
      assert_equal "#!", File.binread(File.join(home, "bin", "broken"), 2)
    end
  end
def test_install_with_bindir_spins_into_that_bindir
  skip("no spinel compiler") unless (Gem::Spinel.compiler rescue nil)
  with_gem_home do |home|
    shout = build_fixture("shout", home)
    greet = build_fixture("greet", home)
    mybin = File.join(home, "mybin")
    out, st = gem("install", "--local", "--no-document", "--bindir", mybin, shout, greet,
                  home: home, env: { "GEMRC" => gemrc(home, "spin_on_install: true\n") })
    assert st.success?, out
    assert_match(%r{spin: greet -> #{Regexp.escape(mybin)}/greet}, out)
    refute_equal "#!", File.binread(File.join(mybin, "greet"), 2)
    refute File.exist?(File.join(home, "bin", "greet"))
  end
end
end
