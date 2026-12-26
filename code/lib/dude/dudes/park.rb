require 'json'
require_relative '../job/find'
require_relative 'claude'
require_relative 'job_keep'
require_relative 'job_row'
require_relative 'parked'
require_relative 'scratch'
require_relative 'seat'
require_relative 'stop'

module Dude
  module Dudes
    class Park < Stop
      def initialize(name, session, parked = Parked.new, seat = Seat.new)
        super(name, session)
        @name = name
        @parked = parked
        @seat = seat
      end

      def call(&announce)
        row = live
        return unless row

        park(row, job_path(row), &announce)
      end

      private

      def live
        super || stopped
      end

      def stopped
        stopped = Loops::Agents.new.rows('--all').select do |row|
          row['state'] == 'stopped'
        end
        JobRow.find(stopped, @session, @name)
      end

      def job_path(row)
        Job::Find.new('sessionId', row['sessionId']).call ||
          Job::Find.new('resumeSessionId', row['sessionId']).call
      end

      def busy?(row, job)
        row['status'] == 'busy' || local_agent?(job)
      end

      def local_agent?(job)
        kinds = job && job.dig('inFlight', 'kinds')
        kinds.to_a.include?('local_agent')
      end

      def park(row, path, &announce)
        job = path && JSON.load_file(path)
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
        path ? JobKeep.new(path).snapshot(job) : {}
      end

      def check(row, job)
        raise Claude::Failed, 'no job' unless row['id']
        raise Claude::Busy, 'busy' if busy?(row, job)
      end

      def remove(row)
        Claude.run('stop', row['id']) unless row['state'] == 'stopped'
        move(row['id'])
        Claude.run('rm', row['id'])
        @seat.call(@name, @session, row)
        true
      end

      def move(job)
        Scratch.new(job).park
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
