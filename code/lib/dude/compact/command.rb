require_relative '../compact'
require_relative 'silo'
require_relative 'session'

module Dude
  class Compact
    class Command
      def initialize(silo, input, local = nil)
        @silo = silo
        @input = input
        @local = local
      end

      def call
        return Silo.new(@silo, @local).call if @silo

        Session.new(@input.read, @local).call
      end
    end
  end
end
