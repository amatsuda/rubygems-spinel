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
  end
end
