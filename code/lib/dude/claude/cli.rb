require_relative 'failed'
require_relative 'named'
require_relative 'busy'
require_relative 'missing'
require_relative 'ask'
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
