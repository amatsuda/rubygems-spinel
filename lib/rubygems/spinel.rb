# frozen_string_literal: true

require "rubygems"
require "fileutils"
require_relative "spinel/version"

module Gem
  # Compiles a gem's executables with Spinel, the Ruby AOT compiler.
  module Spinel
    class Error < Gem::Exception; end

    # One executable: its name, the path it ended up at (the native binary on
    # success, the untouched wrapper on failure), and the compiler output.
    Result = Struct.new(:exe, :path, :ok, :output)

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
          if dep_spec.extensions.any?
            raise Error, "#{spec.full_name} depends on #{dep_spec.full_name}, which has C extensions"
          end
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

    # Compiles +exe+ of +spec+ to +out+. Returns [success, compiler output].
    def self.compile(spec, exe, out, flags: [])
      cmd = [compiler, spec.bin_file(exe), "--strict-require"]
      require_paths(spec).each { |path| cmd.push("-I", path) }
      cmd.push(*flags, "-o", out)
      output = IO.popen(cmd, err: [:child, :out], &:read)
      [$?.success?, output]
    end

    # Compiles every executable of +spec+ and installs each native binary over
    # the RubyGems wrapper at <bindir>/<name.(exe)>: by default the gem home's
    # bin dir and the plain executable name, which is where `gem install`
    # without --bindir or --format-executable put it. The binary is built
    # beside the wrapper and renamed over it, so the swap is atomic and a
    # symlinked wrapper is replaced rather than written through. A failed
    # compile, or a missing wrapper, leaves the bin dir as it was. Yields each
    # Result as it completes; returns them all.
    def self.spin(spec, flags: [], bindir: Gem.bindir(spec.base_dir), name: ->(exe) { exe })
      if spec.extensions.any?
        raise Error, "#{spec.full_name} has C extensions; Spinel cannot compile them"
      end

      spec.executables.map do |exe|
        wrapper = File.join(bindir, name.call(exe))
        result = if File.exist?(wrapper) || File.symlink?(wrapper)
          replace(spec, exe, wrapper, flags)
        else
          Result.new(exe, wrapper, false, "no wrapper at #{wrapper}; nothing to replace")
        end
        yield result if block_given?
        result
      end
    end

    def self.replace(spec, exe, wrapper, flags)
      tmp = "#{wrapper}.spin#{Process.pid}"
      ok, output = compile(spec, exe, tmp, flags: flags)
      if ok
        File.chmod(0o755, tmp)
        File.rename(tmp, wrapper)
      end
      Result.new(exe, wrapper, ok, output)
    ensure
      File.delete(tmp) if File.exist?(tmp)
    end
    private_class_method :replace
  end
end
