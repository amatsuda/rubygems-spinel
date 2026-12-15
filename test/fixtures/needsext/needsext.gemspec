Gem::Specification.new do |s|
  s.name = "needsext"
  s.version = "1.0.0"
  s.summary = "test fixture: depends on a gem with a C extension"
  s.authors = ["fixture"]
  s.files = ["exe/needsext"]
  s.bindir = "exe"
  s.executables = ["needsext"]
  s.add_dependency "withext"
end
