# frozen_string_literal: true

require_relative "test_helper"

class RequirePathsTest < Minitest::Test
  def test_gem_then_dependencies_without_default_gems
    with_gem_home do |home|
      install_fixture("shout", home)
      greet = install_fixture("greet", home)
      paths = Gem::Spinel.require_paths(greet)
      assert_equal [File.join(greet.full_gem_path, "lib"),
                    File.join(home, "gems", "shout-1.0.0", "lib")], paths
    end
  end
def test_dependency_with_extensions_is_refused
  with_gem_home do |home|
    install_fixture("withext", home)
    spec = install_fixture("needsext", home)
    e = assert_raises(Gem::Spinel::Error) { Gem::Spinel.require_paths(spec) }
    assert_match(/needsext-1.0.0 depends on withext-1.0.0, which has C extensions/, e.message)
  end
end
end
