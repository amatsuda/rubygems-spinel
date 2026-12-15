# rubygems-spinel

A RubyGems plugin (and rbenv plugin) that adds **`gem spin`**: compile an installed gem's
executables into native binaries with [Spinel](https://github.com/matz/spinel),
Ruby's ahead-of-time compiler, and install them over the RubyGems wrapper
scripts. With `spin_on_install: true` in your gemrc, `gem install` does it for every gem
it installs.

Spinel compiles whole programs, so a gem turns into a binary only where it is
the root of one: each file the gemspec lists under `executables`. The gem and
its installed dependencies go into that compile as source. There is no
precompiled library artifact, and this plugin does not try to make one.

This is an experiment. See [Status](#status) for how far real gems get.

## Install

### As an rbenv plugin (recommended with rbenv)

```sh
git clone https://github.com/amatsuda/rubygems-spinel.git "$(rbenv root)/plugins/rubygems-spinel"
```

That enables `gem spin` and the install hook for every `gem` and `bundle`
command run through rbenv, on every Ruby version, with nothing installed
into any gem home. The hook only adds the plugin's `lib/` to `RUBYLIB`.

### As a gem

```sh
gem install rubygems-spinel
```

This is per Ruby version. From a checkout, put its `lib/` on the load path
of the `gem` command instead:

```sh
RUBYOPT=-I/path/to/rubygems-spinel/lib gem spin NAME
```

You also need the Spinel compiler. It is built from source; see
[Spinel's README](https://github.com/matz/spinel#quick-start). The plugin
runs `$SPINEL` when that is set, otherwise `spinel` on your PATH.

## Usage

```sh
gem install my-command
gem spin my-command
#=> spin: my-command -> /Users/you/.gem/ruby/4.1.0/bin/my-command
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
gem pristine --only-executables GEM
```

(`--only-executables` rewrites just the wrappers. A plain `gem pristine`
reinstalls the gem, which needs the cached `.gem` file and, with the
install hook on, compiles the binary right back.)

### Updates and reinstalls

RubyGems writes a fresh wrapper whenever it installs a version of the gem,
so `gem update GEM` or `gem install GEM -v NEW` undoes a spin: the new
version has Ruby wrappers until you `gem spin` it again, or until the
install hook below does.

When the bin dir is Ruby's own (`Gem.default_bindir`, the usual case with
rbenv or asdf), RubyGems first notices that the file there is not a wrapper
it wrote and asks `Overwrite the executable?`; without a terminal the answer
is no and the install fails. Answer yes, pass `--force`, or run
`gem pristine --only-executables GEM` first. In any other bin dir the
binary is replaced without asking.

### On `gem install`

```yaml
# ~/.gemrc
spin_on_install: true
```

Now every `gem install` compiles the executables of each gem it installs,
into the bin dir it installs them to (`--bindir` and `--format-executable`
are honoured), and an update re-spins the new version.
It is opt-in because a failure is only a warning: the gem is installed
either way, with its Ruby wrappers, and the output says what Spinel refused.

## Limits

- Gems with C extensions are refused up front, and so is a gem whose
  dependency has one.
- Dependencies must already be installed; `gem spin` does not fetch.
- Whatever Spinel cannot compile, `gem spin` cannot either. Spinel's
  [limitations](https://github.com/matz/spinel/blob/master/docs/limitations.md)
  apply to the gem and to everything it requires.

## Development

```sh
rake test
```

Tests that need the compiler skip when none is found; set `SPINEL` to run
them. The CLI tests run the real `gem` command against a throwaway GEM_HOME.

## License

MIT
