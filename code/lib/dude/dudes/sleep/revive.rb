require_relative '../../loops/agents'
require_relative '../claude'
require_relative 'parked'
require_relative 'restore'

module Dude
  module Dudes
    module Sleep
      class Revive
        LIMIT = 60
        STEP = 0.5

        def initialize(
          launches, parked: Parked.new, agents: Loops::Agents.new,
          clock: -> { Time.now.to_f }, sleeper: ->(step) { Kernel.sleep step }
        )
          @launches = launches
          @parked = parked
          @agents = agents
          @clock = clock
          @sleeper = sleeper
        end

        def failed = @failed ||= {}

        def call
          return {} if @launches.empty?

          waiting = poll(@launches, @clock.call + LIMIT)
          gone = @launches.keys - waiting.keys
          gone.each { |name| revive(name, @launches[name]) }
          waiting.to_h { |name, job| [name, state(job)] }
        end

        private

        def poll(waiting, deadline)
          waiting = look(waiting)
          return waiting if waiting.empty? || @clock.call >= deadline

          @sleeper.call(STEP)
          poll(waiting, deadline)
        end

        def look(waiting)
          live = @agents.rows.select { |row|
            row['pid']
          }.map { |row| row['id'] }
          waiting.reject { |_name, job| live.include?(job) }
        end

        def revive(name, job)
          Restore.new(name, job, @parked).call
        rescue Claude::Failed => e
          failed[name] = e.message
        end

        def state(job)
          row = @agents.rows('--all').find { |found| found['id'] == job }
          row ? row['state'] : 'no session'
        end
      end
    end
  end
end
