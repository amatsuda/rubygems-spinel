# frozen_string_literal: true

require_relative "test_helper"

class RbenvHookTest < Minitest::Test
  HOOK = File.expand_path("../etc/rbenv.d/exec/~rubygems-spinel.bash", __dir__)

  # rbenv sources the hook once per `rbenv exec`; a shim's ruby shebang nests a second exec.
  def rubylib_after_sourcing(times, initial: nil)
    script = (["source '#{HOOK}'"] * times).push('printf %s "$RUBYLIB"').join(" && ")
    IO.popen({ "RUBYLIB" => initial }, ["bash", "-c", script], &:read)
  end

  def test_prepends_lib_to_rubylib
    assert_equal [LIB, "/other"], rubylib_after_sourcing(1, initial: "/other").split(":")
  end

  def test_adds_lib_only_once_when_sourced_repeatedly
    assert_equal 1, rubylib_after_sourcing(3).split(":").count(LIB)
  end

  def test_does_not_add_lib_again_when_already_present
    assert_equal [LIB, "/other"], rubylib_after_sourcing(1, initial: "#{LIB}:/other").split(":")
  end

  # Bundler, and anything else calling Gem.load_env_plugins, loads the plugin found on
  # RUBYLIB before rubygems/command_manager has been required.
  def test_plugin_loads_outside_the_gem_command
    out, st = Open3.capture2e({ "RUBYLIB" => LIB, "RUBYOPT" => nil }, RbConfig.ruby, "-e",
                              'Gem.load_env_plugins; print Gem::CommandManager.instance.command_names.include?("spin")')
    assert st.success?, out
    assert_equal "true", out
  end

  def test_rbenv_exec_gem_sees_the_spin_command
    rbenv = ENV.fetch("PATH", "").split(File::PATH_SEPARATOR).map { |d| File.join(d, "rbenv") }.find { |p| File.executable?(p) }
    skip("no rbenv") unless rbenv
    with_gem_home do |home|
      env = { "RBENV_HOOK_PATH" => File.expand_path("../etc/rbenv.d", __dir__),
              "RUBYOPT" => nil, "RUBYLIB" => nil, "HOME" => home, "GEMRC" => nil }
      out, st = Open3.capture2e(env, rbenv, "exec", "gem", "help", "commands")
      assert st.success?, out
      assert_match(/^\s+spin\s+Compile a gem's executables with Spinel/, out)
    end
  end
end
