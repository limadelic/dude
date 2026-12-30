require_relative 'failure/failed'
require_relative 'failure/named'
require_relative 'failure/busy'
require_relative 'failure/missing'
require_relative 'trust'
require_relative 'call'
require_relative 'start'
require_relative '../shell'

module Dude
  module Claude
    class Cli
      def self.run(...) = Call.new.run(...)

      def self.start(...) = Start.new.run(...)
    end
  end
end
