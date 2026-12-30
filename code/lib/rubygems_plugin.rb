module Dude
  module RubygemsPlugin
    Gem.pre_uninstall do |uninstaller|
      next unless uninstaller.spec.name == 'duder'
      next unless Gem::Specification.find_all_by_name('duder').size == 1

      begin
        require_relative 'dude/start/uninstall'
        include Start
        Uninstall.run
      rescue StandardError, ScriptError => e
        warn "dude uninstall: #{e.message.lines.first.to_s.strip}"
      end
    end
  end
end
