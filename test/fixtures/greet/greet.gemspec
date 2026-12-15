Gem::Specification.new do |s|
  s.name = "greet"
  s.version = "1.0.0"
  s.summary = "test fixture: greets, with a dependency"
  s.authors = ["fixture"]
  s.files = ["lib/greet.rb", "exe/greet", "exe/greet-json"]
  s.bindir = "exe"
  s.executables = ["greet", "greet-json"]
  s.add_dependency "shout", "~> 1.0"
  s.add_dependency "json"
end
