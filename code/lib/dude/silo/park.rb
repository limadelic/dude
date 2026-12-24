require 'json'
require_relative '../job/find'
require_relative 'claude'
require_relative 'parked'
require_relative 'stop'

module Dude
  module Silo
    class Park < Stop
      def initialize(name, session, parked = Parked.new)
        super(session)
        @name = name
        @parked = parked
      end

      def call(&announce)
        row = live
        return unless row

        park(row, job_state(row), &announce)
      end

      private

      def live
        super || stopped
      end

      def stopped
        Loops::Agents.new.rows('--all').find do |row|
          row['sessionId'] == @session && row['state'] == 'stopped'
        end
      end

      def job_state(row)
        path = Job::Find.new('sessionId', row['sessionId']).call
        path && JSON.load_file(path)
      end

      def busy?(row, job)
        row['status'] == 'busy' || local_agent?(job)
      end

      def local_agent?(job)
        kinds = job && job.dig('inFlight', 'kinds')
        kinds.to_a.include?('local_agent')
      end

      def park(row, job)
        check(row, job)
        yield if block_given?
        @parked.save(@name, row['sessionId'], row['cwd'], flags(job))
        remove(row)
      end

      def check(row, job)
        raise Claude::Failed, 'no job' unless row['id']
        raise Claude::Busy, 'busy' if busy?(row, job)
      end

      def remove(row)
        Claude.run('stop', row['id']) unless row['state'] == 'stopped'
        Claude.run('rm', row['id'])
        true
      end

      def flags(job)
        respawn = job && job['respawnFlags']
        respawn && without_name(respawn)
      end

      def without_name(flags)
        at = flags.index('--name')
        return flags unless at

        flags.reject.with_index { |_, i| (at..at + 1).cover?(i) }
      end
    end
  end
end
