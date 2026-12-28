require 'tmpdir'
require_relative 'terminal'
require_relative 'local/session'
require_relative 'uninstall/steps'

module Dude
  class Uninstall
    NOTHING = 'Nothing of dude stayed.'.freeze

    def self.run
      new(Steps.new(Local::Session.home, File.join(Dir.home, 'dom'))).run
    end

    def initialize(steps, dirs = Dir)
      @steps = steps
      @dirs = dirs
      @notes = []
    end

    def run
      folder = @dirs.mktmpdir('dude_uninstall')
      guarded(folder)
      Terminal.puts "dude state went to #{folder}"
      Terminal.puts line
    end

    private

    def guarded(folder)
      @steps.run(folder, @notes)
    rescue StandardError => e
      Terminal.warn "dude uninstall stopped: #{e.message}"
      @notes << 'the rest (uninstall stopped)'
    end

    def line
      return NOTHING if @notes.empty?

      "Stayed: #{(@notes.uniq + ['your files and Claude Code']).join('; ')}"
    end
  end
end
