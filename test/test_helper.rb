# frozen_string_literal: true

require "minitest/autorun"
require "rubygems/spinel"

module SpinelTestHelpers
  SPINEL_CHECKOUT = "/Users/a_matsuda/src/github.com/matz/spinel/spinel"
  ENV["SPINEL"] ||= SPINEL_CHECKOUT if File.executable?(SPINEL_CHECKOUT)

  # Set ENV keys for the block; a nil value deletes the key. Restored afterwards.
  def with_env(hash)
    saved = hash.keys.to_h { |k| [k, ENV[k]] }
    hash.each { |k, v| v.nil? ? ENV.delete(k) : ENV[k] = v }
    yield
  ensure
    saved.each { |k, v| v.nil? ? ENV.delete(k) : ENV[k] = v }
  end
end

Minitest::Test.include SpinelTestHelpers

require "tmpdir"
require "rubygems/package"
require "rubygems/installer"

module SpinelTestHelpers
  FIXTURES = File.expand_path("fixtures", __dir__)

  # A throwaway GEM_HOME for the block; Gem.paths and the spec cache are restored.
  def with_gem_home
    Dir.mktmpdir("spinel-gem-home") do |tmp|
      dir = File.realpath(tmp)
      saved = { "GEM_HOME" => Gem.paths.home, "GEM_PATH" => Gem.paths.path.join(File::PATH_SEPARATOR) }
      Gem.paths = { "GEM_HOME" => dir, "GEM_PATH" => dir }
      Gem::Specification.reset
      begin
        yield dir
      ensure
        Gem.paths = saved
        Gem::Specification.reset
      end
    end
  end

  # Build test/fixtures/<name> into <gem_home>/pkg; returns the .gem path.
  def build_fixture(name, gem_home)
    dir = File.join(FIXTURES, name)
    spec = Dir.chdir(dir) { Gem::Specification.load("#{name}.gemspec") }
    pkg = File.join(gem_home, "pkg")
    FileUtils.mkdir_p(pkg)
    Dir.chdir(dir) { Gem::Package.build(spec, true, false, File.join(pkg, spec.file_name)) }
    File.join(pkg, spec.file_name)
  end

  # Build and install a fixture into gem_home; returns the installed spec.
  def install_fixture(name, gem_home)
    spec = Gem::Installer.at(build_fixture(name, gem_home), install_dir: gem_home).install
    Gem::Specification.reset
    spec
  end
end

require "rbconfig"
require "open3"

module SpinelTestHelpers
  LIB = File.expand_path("../lib", __dir__)

  # Run the real `gem` CLI against +home+ with this checkout's plugin on the
  # load path. HOME is +home+ too, so the user's ~/.gemrc stays out of it.
  # Returns [stdout+stderr, status].
  def gem(*args, home:, env: {})
    base = { "GEM_HOME" => home, "GEM_PATH" => home, "HOME" => home,
             "RUBYOPT" => "-I#{LIB}", "GEMRC" => nil }
    cmd = [Gem.ruby, File.join(RbConfig::CONFIG["bindir"], "gem"), *args]
    out, status = Open3.capture2e(base.merge(env), *cmd)
    [out, status]
  end
end

module SpinelTestHelpers
  # A stand-in compiler that prints its arguments and fails, for tests about
  # what reaches the compiler rather than what it produces.
  def fake_spinel(home)
    path = File.join(home, "fake-spinel")
    File.write(path, "#!/bin/sh\necho \"fake-spinel $*\"\nexit 1\n")
    File.chmod(0o755, path)
    path
  end

  def gemrc(home, content)
    path = File.join(home, "gemrc")
    File.write(path, content)
    path
  end
end
