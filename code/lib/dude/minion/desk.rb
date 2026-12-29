require_relative '../dudes/sleep/parked'
require_relative '../files'
require_relative '../local/session'
require_relative '../settings/settings_file'
require_relative '../transcript/dude_registry'
require_relative 'definitions'
require_relative 'limits'
require_relative 'own'
require_relative 'path'
require_relative 'target'

module Dude
  class Minion
    def self.desk(...) = Desk.new(...)

    class Desk
      include Settings
      Parked = Dudes::Sleep::Parked

      DudeRegistry = Transcript::DudeRegistry
      Session = Local::Session

      def initialize(asked, home = Env.claude)
        @asked = asked
        @home = home
      end

      def name(id)
        session = Session.new(id, @home)
        Target.new(@asked, session, roster, parked).name
      end

      def own(name) = Own.new(name)

      def path(path, cwd) = Path.new(path, cwd)

      def definitions(cwd) = Definitions.new(@home, cwd)

      def pictures
        Array((settings.read || {})['pictures'])
      end

      def limit(name)
        registry = roster
        registry.load
        timeout = (settings.read || {})['timeout']
        Limits.new(timeout).of(name, registry.parentage.dom(name)).first
      end

      def log(transcript, agent)
        base = File.join(transcript.delete_suffix('.jsonl'), 'subagents')
        Files.found(File.join(base, "agent-#{agent}.jsonl"))&.lines || []
      end

      private

      def roster
        DudeRegistry.new(File.join(@home, 'dude', 'roster.json'))
      end

      def parked
        Parked.new(File.join(@home, 'dude', 'off.json'))
      end

      def settings
        SettingsFile.new(File.join(@home, 'dude', 'settings.json'))
      end
    end
  end
end
