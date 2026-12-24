require_relative '../loops/agents'
require_relative 'job_keep'
require_relative 'parked'
require_relative 'scratch'

module Dude
  module Silo
    class Revive
      LIMIT = 60
      STEP = 0.5

      def initialize(
        launches, parked: Parked.new, agents: Loops::Agents.new,
        clock: -> { Time.now.to_f }, sleeper: ->(step) { sleep step }
      )
        @launches = launches
        @parked = parked
        @agents = agents
        @clock = clock
        @sleeper = sleeper
      end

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
        live = @agents.rows.select { |row| row['pid'] }.map { |row| row['id'] }
        waiting.reject { |_name, job| live.include?(job) }
      end

      def revive(name, job)
        row = @parked.read[name]
        restore(row, job) if row
        @parked.forget(name)
      end

      def restore(row, job)
        JobKeep.new(state_path(job)).restore(row)
        Scratch.new(row['job']).restore(job) if row['job']
      end

      def state_path(job)
        File.join(Dir.home, '.claude', 'jobs', job, 'state.json')
      end

      def state(job)
        row = @agents.rows('--all').find { |found| found['id'] == job }
        row ? row['state'] : 'no job'
      end
    end
  end
end
