require_relative '../dudes/sleep/parked'
require_relative '../claude/job/find'
require_relative '../claude/job/state'

module Dude
  module Helpers
    class Lookup
      include Claude::Job
      Parked = Dudes::Sleep::Parked

      def initialize(rows)
        @rows = rows
      end

      def id(name, row)
        return row['id'] if row['removed']

        live(name, row['id']) || parked(name) || resumed(row['id']) ||
          stopped(name)
      end

      private

      def resumed(id)
        path = Find.session(id)
        return id unless path

        State.read(path)['resumeSessionId'] || id
      end

      def live(name, roster)
        hit = pick(live_rows(name), roster)
        hit['sessionId'] if hit
      end

      def parked(name)
        Parked.new.read.dig(name, 'id')
      end

      def stopped(name)
        rows = @rows.select { |other| other['name'] == name && !other['pid'] }
        rows.first['sessionId'] if rows.one?
      end

      def live_rows(name)
        @rows.select { |row| row['name'] == name && row['pid'] }
      end

      def pick(rows, roster)
        rows.find { |row| row['sessionId'] == roster } || rows.first
      end
    end
  end
end
