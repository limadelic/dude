require_relative '../env'
require_relative '../files'
require_relative '../terminal'
require_relative 'uninstall/steps'

module Dude
  module Start
    class Uninstall
      NOTHING = 'Nothing of dude stayed.'.freeze

      def self.run
        new(Steps.new(Env.claude, File.join(Env.home, 'dom'))).run
      end

      def initialize(steps)
        @steps = steps
        @notes = []
      end

      def run
        folder = Files.mktmpdir('dude_uninstall')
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
end
