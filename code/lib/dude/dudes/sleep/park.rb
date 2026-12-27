require_relative '../../job/find'
require_relative '../../job/state'
require_relative '../../loops/agents'
require_relative '../claude'
require_relative 'run/keep'
require_relative 'run/row'
require_relative 'parked'
require_relative 'scratch'
require_relative 'seat'
require_relative 'stop'

module Dude
  module Dudes
    module Sleep
      class Park < Stop
        Deps = Struct.new(:agents, :state, :finder, :scratch, :keep, :claude)

        def initialize(
          name, session, parked = Parked.new, seat = Seat.new, dead: false,
          deps: Deps.new(
            Loops::Agents.new, Job::State, Job::Find, Scratch, Run::Keep, Claude
          )
        )
          super(name, session)
          @parked = parked
          @seat = seat
          @dead = dead
          @deps = deps
        end

        def live?
          !live.nil?
        end

        def call(&announce)
          row = live
          return unless row

          park(row, job_path(row), &announce)
        end

        private

        def live
          Run::Row.find(@deps.agents.rows, @session, @name) || stopped || corpse
        end

        def corpse
          return unless @dead

          @corpse = gone
        end

        def stopped
          stopped = @deps.agents.rows('--all').select do |row|
            row['state'] == 'stopped'
          end
          Run::Row.find(stopped, @session, @name)
        end

        def gone
          return unless @session

          @deps.agents.rows('--all').find do |row|
            !row['pid'] && row['sessionId'] == @session
          end
        end

        def job_path(row)
          @deps.finder.new('sessionId', row['sessionId']).call ||
            @deps.finder.new('resumeSessionId', row['sessionId']).call
        end

        def busy?(row, job)
          row['status'] == 'busy' || local_agent?(job)
        end

        def local_agent?(job)
          kinds = job && job.dig('inFlight', 'kinds')
          kinds.to_a.include?('local_agent')
        end

        def park(row, path, &announce)
          job = path && @deps.state.read(path)
          check(row, job)
          yield if block_given?
          save(row, job, path)
          remove(row)
        end

        def save(row, job, path)
          @parked.save(
            @name, row['sessionId'], row['cwd'], flags(job),
            keep(path, job).merge('job' => row['id'])
          )
        end

        def keep(path, job)
          path ? @deps.keep.new(path).snapshot(job) : {}
        end

        def check(row, job)
          raise Claude::Failed, 'no job' unless row['id']
          raise Claude::Busy, 'busy' if busy?(row, job)
        end

        def remove(row)
          @deps.claude.run('stop', row['id']) unless halted?(row)
          move(row['id'])
          @deps.claude.run('rm', row['id'])
          @seat.call(@name, @session, row)
          true
        end

        def halted?(row)
          row['state'] == 'stopped' || row.equal?(@corpse)
        end

        def move(job)
          @deps.scratch.new(job).park
        rescue SystemCallError => e
          raise Claude::Failed, e.message
        end

        def flags(job)
          respawn = job && job['respawnFlags']
          respawn && without_name(respawn)
        end

        def without_name(flags)
          at = flags.index { |word| name?(word) }
          return flags unless at

          size = flags[at] == '--name' ? 2 : 1
          flags.reject.with_index { |_, i| (at...at + size).cover?(i) }
        end

        def name?(word) = word == '--name' || word.start_with?('--name=')
      end
    end
  end
end
