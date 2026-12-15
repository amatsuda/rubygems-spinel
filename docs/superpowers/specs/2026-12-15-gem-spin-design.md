# `gem spin` — compile a gem's executables with Spinel

## Intent

Make Spinel feel native to the Ruby toolchain people already use: a RubyGems
plugin so that a gem RubyGems installed gets its executables compiled with
Spinel, by hand (`gem spin NAME`) or as part of `gem install`.

## The constraint that shapes it

Spinel is whole-program AOT. A gem only becomes a binary when it is the root
of a program, so "compile the gem" means "compile each executable the gemspec
declares", with the gem and its dependencies as source inputs. There is no
precompiled library artifact.

## Goals / non-goals

- Goal: `gem spin NAME` turns the installed `NAME` executables into native
  binaries; `gem install` can do the same when opted in.
- Goal: a failed compile is visible and harmless.
- Non-goals: library gems without executables (a compatibility probe), gems
  with C extensions, replacing `spin` or `bundler-spinel`.

## Approaches considered

- **A. Standalone plugin gem driving `spinel` directly (chosen).** RubyGems
  resolves the dependency tree; the plugin turns activated specs' require
  paths into `-I` flags. Nothing new to learn beyond RubyGems' API.
- B. Generate a `spin.toml` and call `spin build`: spin packages put
  `name.rb` at the root, gems use `lib/`; spin has no notion of installed
  gems. A layout fight.
- C. Extend bundler-spinel: Bundler's surface, not RubyGems'.

## Design

- Gem `rubygems-spinel`, repo `amatsuda/rubygems-spinel`, pure Ruby.
  Command name `gem spin`.
- `gem spin NAME [VERSION] [-- spinel flags]`: find the installed spec,
  activate it (resolving dependencies), compile each executable in its
  bindir with `--strict-require` and `-I <path>` for every activated spec's
  full require paths. Each success replaces the RubyGems wrapper script in
  `Gem.bindir` with the native binary (`gem pristine` / reinstall restores
  the wrapper).
- A refused compile leaves the wrapper untouched and prints Spinel's output;
  exit status is non-zero if any executable failed.
- Compiler: `$SPINEL`, else `spinel` on PATH.
- Install hook: `Gem.post_install` in `rubygems_plugin.rb` runs the same
  compile when `Gem.configuration[:spin]` is truthy (`spin: true` in
  `~/.gemrc`). Opt-in.
- Proof: a fixture gem with an executable and one dependency, built,
  installed and spun end to end; then one or two real CLI gems.

## Left to the builder

File layout inside the gem, exact messages, how tests drive `gem` (likely a
throwaway GEM_HOME).
