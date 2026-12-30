require_relative '../../claude/job/find'
require_relative '../../claude/job/state'
require_relative '../../claude/agents'
require_relative '../../claude/cli'
require_relative 'run/keep'
require_relative 'run/row'
require_relative 'parked'
require_relative 'scratch'
require_relative 'seat'
require_relative 'stop'
require_relative 'shelf'

module Dude
  module Dudes
    module Sleep
      class Park < Stop
        include Claude
        include Failure
        include Job
        include Run::Saving

        def initialize(
          name, session, parked = Parked.new, seat = Seat.new, dead: false
        )
          super(name, session)
          @parked = parked
          @seat = seat
          @dead = dead
          @agents = Agents.new
        end

        def live? = !live.nil?

        def call(&announce)
          row = live
          return unless row

          park(row, Find.session(row['sessionId']), &announce)
        end

        def shelve = Shelf.new(@name, @session, @parked).call

        private

        def live
          Row.find(@agents.rows, @session, @name) || stopped || corpse
        end

        def corpse
          return unless @dead && @session

          @corpse = @agents.rows('--all').find do |row|
            !row['pid'] && row['sessionId'] == @session
          end
        end

        def stopped
          return unless @session

          halted.find { |row| row['sessionId'] == @session } || by_id
        end

        def by_id
          halted.find do |row|
            row['name'] == @name && row['id'] == @session[0, 8]
          end
        end

        def halted
          @agents.rows('--all').select do |row|
            %w[stopped done].include?(row['state'])
          end
        end

        def busy?(row, job)
          row['status'] == 'busy' ||
            (row['status'] != 'waiting' && local_agent?(job))
        end

        def local_agent?(job)
          kinds = job && job.dig('inFlight', 'kinds')
          kinds.to_a.include?('local_agent')
        end

        def park(row, path, &announce)
          job = path && State.read(path)
          check(row, job)
          yield if block_given?
          save(row, job, path)
          remove(row)
        end

        def check(row, job)
          raise Named, "#{@name} has no session" unless row['id']
          return unless busy?(row, job)

          text = "#{@name} is busy, try again when the work is done"
          raise Busy, text
        end

        def remove(row)
          Cli.run('stop', row['id']) unless halted?(row)
          move(row['id'])
          Cli.run('rm', row['id'])
          @seat.call(@name, @session, row)
          true
        end

        def halted?(row)
          row['state'] == 'stopped' || row.equal?(@corpse) ||
            (row['state'] == 'done' && !row['pid'])
        end

        def move(job)
          Scratch.new(job).park
        rescue SystemCallError => e
          raise Failed, e.message
        end
      end
    end
  end
end
