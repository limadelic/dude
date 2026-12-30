require_relative '../../claude/cli'
require_relative '../../dudes/sleep/revive'
require_relative '../../dudes/sleep/wake'
require_relative '../../dudes/sleep/arrive'

module Dude
  module Helpers
    module Power
      class Relaunch
        include Dudes::Sleep
        Failed = Claude::Failure::Failed
        NoState = Claude::Failure::NoState
        Named = Claude::Failure::Named
        LIMIT = Revive::LIMIT

        def initialize(targets)
          @targets = targets
        end

        def call
          starts = @targets.map { |name, id, folder| start(name, id, folder) }
          revive = Revive.new(launches(starts))
          waits = revive.call
          seat(starts.map { |start| settle(start, waits, revive.failed) })
        end

        private

        def seat(settled)
          settled.map { |name, status, job| seat_one(name, status, job) }
        end

        def seat_one(name, status, job)
          return [name, status, job] unless status == :launched

          Arrive.new(name, job).call
          [name, status, job]
        rescue Failed => e
          [name, :failed, failure(name, e)]
        end

        def start(name, id, folder)
          return [name, :failed, "#{name} has no session"] unless id

          job = Wake.new(name, id, folder).call
          [name, job ? :launched : :on, job]
        rescue Failed => e
          [name, :failed, failure(name, e)]
        end

        def failure(name, error)
          return error.message if error.is_a?(NoState)
          return error.message if error.is_a?(Named)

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
