# frozen_string_literal: true

require_relative "test_helper"

class CliTest < Minitest::Test
  def test_spin_installs_native_binary
    skip("no spinel compiler") unless (Gem::Spinel.compiler rescue nil)
    with_gem_home do |home|
      install_fixture("shout", home)
      install_fixture("greet", home)
      out, st = gem("spin", "greet", home: home)
      assert st.success?, out
      assert_match(%r{spin: greet -> .*/bin/greet}, out)
      assert_equal "HELLO WORLD!\n", `#{home}/bin/greet`
    end
  end

  def test_failed_compile_is_reported_and_exits_nonzero
    skip("no spinel compiler") unless (Gem::Spinel.compiler rescue nil)
    with_gem_home do |home|
      install_fixture("broken", home)
      out, st = gem("spin", "broken", home: home)
      refute st.success?
      assert_match(/spin: broken failed/, out)
      assert_match(/no_such_feature_xyz/, out)
    end
  end

  def test_no_executables_is_an_error
    with_gem_home do |home|
      install_fixture("shout", home)
      out, st = gem("spin", "shout", home: home)
      refute st.success?
      assert_match(/has no executables/, out)
    end
  end

  def test_unknown_gem_is_an_error
    with_gem_home do |home|
      out, st = gem("spin", "nosuchgem", home: home)
      refute st.success?
      assert_match(/nosuchgem/, out)
    end
  end

  def test_missing_gem_name_is_an_error
    with_gem_home do |home|
      out, st = gem("spin", home: home)
      refute st.success?
      assert_match(/specify a gem name/i, out)
    end
  end
  def test_flags_after_double_dash_reach_the_compiler
    with_gem_home do |home|
      install_fixture("broken", home)
      out, st = gem("spin", "broken", "--", "-O", "3", "--jobs=4",
                    home: home, env: { "SPINEL" => fake_spinel(home) })
      refute st.success?
      assert_match(/fake-spinel .*--strict-require .*-O 3 --jobs=4 -o /, out)
    end
  end

  def test_spin_works_with_the_install_opt_in_present
    with_gem_home do |home|
      install_fixture("shout", home)
      out, st = gem("spin", "shout", home: home, env: { "GEMRC" => gemrc(home, "spin_on_install: true
") })
      refute st.success?
      assert_match(/has no executables/, out)
    end
  end
end
