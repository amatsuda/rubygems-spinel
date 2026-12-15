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
