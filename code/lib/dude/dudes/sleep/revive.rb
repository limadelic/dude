require_relative '../../loops/agents'
require_relative '../claude'
require_relative '../../clock'
require_relative 'parked'
require_relative 'restore'

module Dude
  module Dudes
    def self.limit = Sleep.limit
    def self.revive(...) = Sleep.revive(...)

    module Sleep
      def self.limit = Revive.limit
      def self.revive(...) = Revive.new(...)

      class Revive
        Agents = Loops::Agents

        def self.limit = LIMIT

        LIMIT = 60
        STEP = 0.5

        def initialize(
          launches, parked: Parked.new, agents: Agents.new
        )
          @launches = launches
          @parked = parked
          @agents = agents
        end

        def failed = @failed ||= {}

        def call
          return {} if @launches.empty?

          waiting = poll(@launches, Clock.now.to_f + LIMIT)
          gone = @launches.keys - waiting.keys
          gone.each { |name| revive(name, @launches[name]) }
          waiting.to_h { |name, job| [name, state(job)] }
        end

        private

        def poll(waiting, deadline)
          waiting = look(waiting)
          return waiting if waiting.empty? || Clock.now.to_f >= deadline

          Clock.pause(STEP)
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
        rescue Claude.failed => e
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
