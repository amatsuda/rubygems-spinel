Gem::Specification.new do |s|
  s.name = "withext"
  s.version = "1.0.0"
  s.summary = "test fixture: a gem with a C extension"
  s.authors = ["fixture"]
  s.files = ["exe/withext", "ext/withext/extconf.rb", "ext/withext/withext.c"]
  s.bindir = "exe"
  s.executables = ["withext"]
  s.extensions = ["ext/withext/extconf.rb"]
end
