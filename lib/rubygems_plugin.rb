# frozen_string_literal: true

require "rubygems/command_manager"
require "rubygems/spinel"
require "rubygems/commands/spin_command"

Gem::CommandManager.instance.register_command :spin

# With `spin_on_install: true` in a gemrc, every installed gem's executables are compiled
# with Spinel. A failure of any kind is a warning: the install itself stands.
Gem.post_install do |installer|
  next true unless Gem.configuration[:spin_on_install]

  spec = installer.spec
  next true if spec.executables.empty?

  ui = installer.ui
  begin
    Gem::Spinel.spin(spec, bindir: installer.bin_dir,
                           name: installer.method(:formatted_program_filename)) do |r|
      if r.ok
        ui.say "spin: #{r.exe} -> #{r.path}"
      else
        ui.alert_warning "spin: #{r.exe} failed:\n#{r.output}"
      end
    end
  rescue Gem::Spinel::Error, StandardError => e
    ui.alert_warning "spin: #{e.message}"
  end
  true
end
