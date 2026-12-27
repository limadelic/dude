require 'json'

module Dude
  module Disk
    class Measured
      OLD = 2 * 60 * 60

      def self.path = File.join(Dir.home, '.claude', 'dude', 'disk.json')

      def self.load
        new(File.read(path))
      rescue Errno::ENOENT
        nil
      end

      def initialize(text)
        @last = JSON.parse(text)['last']
      end

      def sizes
        totals = @last['totals']
        { 'dude' => totals['claude'].round, 'tmp' => totals['tmp'].round }
      end

      def note(now = Time.now)
        time = Time.at(@last['at'])
        time.strftime('measured %b %-d %H:%M') if now - time > OLD
      end
    end
  end
end
