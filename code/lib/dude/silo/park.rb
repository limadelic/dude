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
        raise Claude::Failed, 'no job' unless row['id']

        park(row, &announce)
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

      def park(row)
        yield if block_given?
        @parked.save(@name, row['sessionId'], row['cwd'], flags(row))
        Claude.run('stop', row['id']) unless row['state'] == 'stopped'
        Claude.run('rm', row['id'])
        true
      end

      def flags(row)
        path = Job::Find.new('sessionId', row['sessionId']).call
        return unless path

        respawn = JSON.load_file(path)['respawnFlags']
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
