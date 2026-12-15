# rubygems-spinel

A RubyGems plugin that adds **`gem spin`**: compile an installed gem's
executables into native binaries with [Spinel](https://github.com/matz/spinel),
Ruby's ahead-of-time compiler, and install them over the RubyGems wrapper
scripts. With `spin: true` in your gemrc, `gem install` does it for every gem
it installs.

Spinel compiles whole programs, so a gem turns into a binary only where it is
the root of one: each file the gemspec lists under `executables`. The gem and
its installed dependencies go into that compile as source. There is no
precompiled library artifact, and this plugin does not try to make one.

This is an experiment. See [Status](#status) for how far real gems get.

## Install

```sh
gem install rubygems-spinel
```

or, from a checkout, put its `lib/` on the load path of the `gem` command:

```sh
RUBYOPT=-I/path/to/rubygems-spinel/lib gem spin NAME
```

You also need the Spinel compiler. It is built from source; see
[Spinel's README](https://github.com/matz/spinel#quick-start). The plugin
runs `$SPINEL` when that is set, otherwise `spinel` on your PATH.

## Usage

```sh
gem install cowsay
gem spin cowsay
#=> spin: cowsay -> /Users/you/.gem/ruby/4.1.0/bin/cowsay
```

```
gem spin GEM [VERSION] [-- SPINEL_FLAGS]
```

- `GEM` is an installed gem; `VERSION` is a requirement such as `"~> 1.0"`
  (default: the newest installed).
- Anything after `--` goes to `spinel` as it is, for example
  `gem spin foo -- -O 3 --jobs=4`.
- Every compile runs with `--strict-require`, so a `require` that Spinel
  cannot resolve is a compile error rather than a surprise at run time.
- A dependency that is a default gem on your Ruby (json, optparse, ...) is not
  passed to Spinel; Spinel's own package of that name is used instead.

Each executable that compiles replaces the wrapper script RubyGems wrote in
the gem home's `bin/`, so the command on your PATH is now the native program.
A compile that fails prints Spinel's output and leaves that wrapper as it
was; `gem spin` then exits 1. To get a wrapper back after a successful spin:

```sh
gem pristine GEM
```

### On `gem install`

```yaml
# ~/.gemrc
spin: true
```

Now every `gem install` compiles the executables of each gem it installs.
It is opt-in because a failure is only a warning: the gem is installed
either way, with its Ruby wrappers, and the output says what Spinel refused.

## Limits

- Gems with C extensions are refused up front.
- Dependencies must already be installed; `gem spin` does not fetch.
- Whatever Spinel cannot compile, `gem spin` cannot either. Spinel's
  [limitations](https://github.com/matz/spinel/blob/master/docs/limitations.md)
  apply to the gem and to everything it requires.

## Status

Tried on 2026-12-15 against Spinel 2026.11.29+7048 (8f331858e3), Ruby 4.1,
RubyGems 4.1.1:

| gem | result |
|-----|--------|
| cowsay 0.3.0 | **compiles** (8 s, 1.9 MB binary); at run time it stops on a computed `require` in `cowsay/character.rb`, which Spinel cannot resolve statically |
| rake 13.4.2 | refused: `Pathname` used without `require "pathname"` |
| gist 6.1.0 | refused: `Object#extend`, `IO.popen`, a dynamic constant lookup |
| lolcat 100.0.1 | refused: its dependency optimist requires `open-uri`, which Spinel does not provide |
| kramdown 2.6.1 | refused: a computed `require` in `bin/kramdown` may reload the entry file |
| asciidoctor 2.0.26 | refused: a load-order case Spinel's load model does not take yet |

So the plumbing works, and what a gem meets is Spinel's own compatibility
surface. The test suite's fixture gem (an executable, a dependency, and a
default-gem dependency) compiles and runs.

## Development

```sh
rake test
```

Tests that need the compiler skip when none is found; set `SPINEL` to run
them. The CLI tests run the real `gem` command against a throwaway GEM_HOME.

## License

MIT
