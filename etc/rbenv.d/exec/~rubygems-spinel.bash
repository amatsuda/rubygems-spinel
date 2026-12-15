# rbenv exec hook: put this plugin's lib/ on Ruby's load path so RubyGems
# finds rubygems_plugin.rb in every `gem` and `bundle` run through rbenv.
#
# The RUBYLIB handling is borrowed from rbenv-gem-rehash,
# https://github.com/sstephenson/rbenv-gem-rehash (MIT):
#
# Copyright (c) 2013 Sam Stephenson <<sstephenson@gmail.com>>
# Copyright (c) 2013 Joshua Peek <<josh@joshpeek.com>>
#
# Permission is hereby granted, free of charge, to any person obtaining
# a copy of this software and associated documentation files (the
# "Software"), to deal in the Software without restriction, including
# without limitation the rights to use, copy, modify, merge, publish,
# distribute, sublicense, and/or sell copies of the Software, and to
# permit persons to whom the Software is furnished to do so, subject to
# the following conditions:
#
# The above copyright notice and this permission notice shall be
# included in all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
# EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
# MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
# NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE
# LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION
# OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION
# WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

# Remember the current directory, then change to the plugin's lib/.
cwd="$PWD"
cd "${BASH_SOURCE%/*}/../../../lib"

# Only once: a shim's `#!/usr/bin/env ruby` shebang runs this hook again
# through a nested `rbenv exec`, and RubyGems would load the plugin once
# per copy.
case ":$RUBYLIB:" in
  *":$PWD:"*) ;;
  *) export RUBYLIB="$PWD:$RUBYLIB" ;;
esac

cd "$cwd"
