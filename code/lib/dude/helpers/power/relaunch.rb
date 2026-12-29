require_relative '../../dudes/claude'
require_relative '../../dudes/sleep/revive'
require_relative '../../dudes/sleep/wake'

module Dude
  module Helpers
    module Power
      class Relaunch
        Sleep = Dudes::Sleep
        include Sleep
        LIMIT = Revive::LIMIT

        def initialize(targets)
          @targets = targets
        end

        def call
          starts = @targets.map { |name, id, folder| start(name, id, folder) }
          revive = Revive.new(launches(starts))
          waits = revive.call
          starts.map { |start| settle(start, waits, revive.failed) }
        end

        private

        def start(name, id, folder)
          return [name, :failed, "#{name} has no session"] unless id

          job = Wake.new(name, id, folder).call
          [name, job ? :launched : :on, job]
        rescue Dudes.failed => e
          [name, :failed, failure(name, e)]
        end

        def failure(name, error)
          return error.message if error.is_a?(Dudes.stateless)
          return error.message if error.is_a?(Dudes.claude_named)

          "#{name}: #{error.message}"
        end

        def launches(starts)
          found = starts.select { |_name, status, _job| status == :launched }
          found.to_h { |name, _status, job| [name, job] }
        end

        def settle((name, status, value), waits, failed)
          return [name, :failed, failed[name]] if failed.key?(name)
          return [name, status, value] unless waits.key?(name)

          limit = LIMIT
          text = "#{name}: not live after #{limit} s, state #{waits[name]}"
          [name, :failed, text]
        end
      end
    end
  end
end
