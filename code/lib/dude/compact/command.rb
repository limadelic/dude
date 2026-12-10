require_relative '../compact'
require_relative 'silo'
require_relative 'session'

module Dude
  class Compact
    class Command
      def initialize(silo, input)
        @silo = silo
        @input = input
      end

      def call
        return Silo.new(@silo).call if @silo

        Session.new(@input.read).call
      end
    end
  end
end
