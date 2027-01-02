require_relative '../dudes/sleep/parked'
require_relative '../files'
require_relative '../claude/session'
require_relative '../claude/settings/settings_record'
require_relative '../dudes/roster/reader'
require_relative 'saved'
require_relative 'stint'
require_relative 'target'

module Dude
  class Minion
    class Desk
      include Claude::Settings
      Parked = Dudes::Sleep::Parked
      Reader = Dudes::Roster::Reader
      Session = Claude::Session

      attr_reader :home

      def initialize(asked, home = Env.claude)
        @asked = asked
        @home = home
      end

      def name(id)
        session = Session.new(id, @home)
        Target.new(@asked, session, roster, parked).name
      end

      def pictures = saved.pictures

      def cards = saved.cards

      def limit(name)
        registry = roster
        registry.load
        saved.of(name, registry.parentage.dom(name)).first
      end

      def log(transcript, agent)
        base = File.join(transcript.delete_suffix('.jsonl'), 'subagents')
        Files.found(File.join(base, "agent-#{agent}.jsonl"))&.lines || []
      end

      def jobs(transcript, prompt)
        return [] unless transcript && prompt

        base = File.join(transcript.delete_suffix('.jsonl'), 'subagents')
        Files.glob(File.join(base, 'agent-*.jsonl')).filter_map do
          Files.found(_1)&.lines if asked?(_1, prompt)
        end
      end

      def left(name, transcript, agent)
        Stint.new(log(transcript, agent), limit(name)).seconds_left
      end

      private

      def asked?(path, prompt)
        row = Files.data(Files.head(path))
        message = row['message'] if row.is_a?(Hash)
        message.is_a?(Hash) && message['content'] == prompt
      end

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
