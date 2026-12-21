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
        return :busy if row['state'] == 'busy'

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
        raise Claude::Failed, 'no job' unless row['id']

        @parked.save(@name, row['sessionId'], row['cwd'])
        stop_and_remove(row)
      end

      def stop_and_remove(row)
        Claude.run('stop', row['id']) unless row['state'] == 'stopped'
        Claude.run('rm', row['id'])
        true
      end
    end
  end
end
