require_relative '../dudes/sleep/parked'
require_relative '../files'
require_relative '../claude/session'
require_relative '../claude/settings/settings_record'
require_relative '../dudes/roster/reader'
require_relative 'definitions'
require_relative 'saved'
require_relative 'target'

module Dude
  class Minion
    class Desk
      include Claude::Settings
      Parked = Dudes::Sleep::Parked
      Reader = Dudes::Roster::Reader
      Session = Claude::Session

      def initialize(asked, home = Env.claude)
        @asked = asked
        @home = home
      end

      def name(id)
        session = Session.new(id, @home)
        Target.new(@asked, session, roster, parked).name
      end

      def definitions(cwd) = Definitions.new(@home, cwd)

      def pictures = saved.pictures

      def limit(name)
        registry = roster
        registry.load
        saved.limits.of(name, registry.parentage.dom(name)).first
      end

      def log(transcript, agent)
        base = File.join(transcript.delete_suffix('.jsonl'), 'subagents')
        Files.found(File.join(base, "agent-#{agent}.jsonl"))&.lines || []
      end

      private

      def roster
        Reader.new(File.join(@home, 'dude', 'roster.json'))
      end

      def parked
        Parked.new(File.join(@home, 'dude', 'off.json'))
      end

      def saved
        Saved.new(SettingsRecord.new(File.join(@home, 'dude', 'settings.json')))
      end
    end
  end
end
