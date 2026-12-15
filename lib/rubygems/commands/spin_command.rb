# frozen_string_literal: true

require "rubygems/command"
require "rubygems/spinel"

# gem spin GEM [VERSION] [-- SPINEL_FLAGS]
class Gem::Commands::SpinCommand < Gem::Command
  def initialize
    super "spin", "Compile a gem's executables with Spinel and install them as native binaries"
  end

  def arguments # :nodoc:
    "GEM           name of the installed gem to compile\n" \
      "VERSION       version requirement (default: the newest installed)\n" \
      "SPINEL_FLAGS  anything after `--` goes to the spinel compiler"
  end

  def usage # :nodoc:
    "#{program_name} GEM [VERSION] [-- SPINEL_FLAGS]"
  end

  def description # :nodoc:
    <<~DESC
      Compiles each executable of an installed gem into a native binary with
      Spinel (https://github.com/matz/spinel) and installs the binary over the
      RubyGems wrapper script, so the command on your PATH becomes native.
      The gem and its installed dependencies are compiled in as source.

      The compiler is $SPINEL, or `spinel` on PATH. Flags after `--` go to it.
      A failed compile leaves the wrapper as it was and prints Spinel's output;
      `gem pristine --only-executables GEM` restores a replaced wrapper, and
      installing another version of the gem writes a fresh wrapper too.
      
      With `spin_on_install: true` in ~/.gemrc, `gem install` does the same for
      every gem it installs.
    DESC
  end

  # Flags after `--`, passed to the spinel compiler as they are. RubyGems
  # cuts them off before the command sees its arguments and hands them over
  # as the build args.
  def spinel_flags
    Array(options[:build_args])
  end

  def execute
    name = options[:args][0] or raise Gem::CommandLineError, "Please specify a gem name"
    version = options[:args][1] || Gem::Requirement.default
    spec = Gem::Specification.find_by_name(name, version)

    if spec.executables.empty?
      alert_error "#{spec.full_name} has no executables"
      terminate_interaction 1
    end

    failed = false
    Gem::Spinel.spin(spec, flags: spinel_flags) do |r|
      if r.ok
        say "spin: #{r.exe} -> #{r.path}"
      else
        failed = true
        alert_error "spin: #{r.exe} failed:\n#{r.output}"
      end
    end
    terminate_interaction 1 if failed
  rescue Gem::MissingSpecError, Gem::Spinel::Error => e
    alert_error e.message
    terminate_interaction 1
  end
end
