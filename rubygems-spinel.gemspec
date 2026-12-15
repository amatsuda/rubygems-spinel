# frozen_string_literal: true

require_relative "lib/rubygems/spinel/version"

Gem::Specification.new do |s|
  s.name = "rubygems-spinel"
  s.version = Gem::Spinel::VERSION
  s.summary = "gem spin: compile a gem's executables with Spinel"
  s.description = "A RubyGems plugin that compiles an installed gem's executables " \
                  "into native binaries with Spinel, by hand (gem spin NAME) or on gem install."
  s.authors = ["Akira Matsuda"]
  s.email = ["ronnie@dio.jp"]
  s.homepage = "https://github.com/amatsuda/rubygems-spinel"
  s.license = "MIT"
  s.required_ruby_version = ">= 3.3"
  s.files = Dir["lib/**/*.rb", "etc/**/*"] + %w[README.md]
end
