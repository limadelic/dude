require_relative '../silo/claude'
require_relative '../silo/revive'
require_relative '../silo/wake'

module Dude
  module Helpers
    class Relaunch
      def initialize(targets)
        @targets = targets
      end

      def call
        starts = @targets.map { |name, id, folder| start(name, id, folder) }
        waits = Dude::Silo::Revive.new(launches(starts)).call
        starts.map { |start| settle(start, waits) }
      end

      private

      def start(name, id, folder)
        return [name, :failed, "no session: #{name}"] unless id

        job = Dude::Silo::Wake.new(name, id, folder).call
        [name, job ? :launched : :on, job]
      rescue Dude::Silo::Claude::Failed => e
        [name, :failed, "#{name}: #{e.message}"]
      end

      def launches(starts)
        found = starts.select { |_name, status, _job| status == :launched }
        found.to_h { |name, _status, job| [name, job] }
      end

      def settle((name, status, value), waits)
        return [name, status, value] unless waits.key?(name)

        limit = Dude::Silo::Revive::LIMIT
        text = "#{name}: not live after #{limit} s, state #{waits[name]}"
        [name, :failed, text]
      end
    end
  end
end
