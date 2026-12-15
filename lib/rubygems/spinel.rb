# frozen_string_literal: true

require "rubygems"
require_relative "spinel/version"

module Gem
  # Compiles a gem's executables with Spinel, the Ruby AOT compiler.
  module Spinel
    class Error < Gem::Exception; end

    # The Spinel compiler: $SPINEL when set, otherwise `spinel` on PATH.
    def self.compiler
      if (env = ENV["SPINEL"])
        return env if File.executable?(env)

        raise Error, "SPINEL=#{env} is not an executable"
      end

      ENV.fetch("PATH", "").split(File::PATH_SEPARATOR).each do |dir|
        path = File.join(dir, "spinel")
        return path if File.executable?(path)
      end
      raise Error, "spinel not found on PATH (set SPINEL to the compiler)"
    end

# The -I roots for compiling +spec+: its own require paths, then those of
# every transitive runtime dependency. A dependency that is a default gem
# on this Ruby is left out: Spinel supplies its own package for it, and an
# -I root would shadow that package.
def self.require_paths(spec)
  paths = []
  seen = {}
  walk = lambda do |s|
    return if seen[s.name]

    seen[s.name] = true
    paths.concat(s.full_require_paths)
    s.runtime_dependencies.each do |dep|
      next if default_gem_names.include?(dep.name)

      dep_spec = dep.to_spec or raise Error, "#{dep} is not installed"
      walk.call(dep_spec)
    end
  end
  walk.call(spec)
  paths.uniq
end

def self.default_gem_names
  Gem::Specification.default_stubs.map(&:name)
end
private_class_method :default_gem_names
  end
end
