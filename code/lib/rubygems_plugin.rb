require_relative 'dude/terminal'

module Dude
  module RubygemsPlugin
    include Gem
    Gem.pre_uninstall do |uninstaller|
      next unless uninstaller.spec.name == 'duder'
      next unless Specification.find_all_by_name('duder').size == 1

      begin
        require_relative 'dude/start/uninstall'
        include Start
        Uninstall.run
      rescue StandardError, ScriptError => e
        Terminal.warn "dude uninstall: #{e.message.lines.first.to_s.strip}"
      end
    end
  end
end
