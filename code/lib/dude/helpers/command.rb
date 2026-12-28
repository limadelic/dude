require 'thor'
require_relative '../terminal'
require_relative 'help'

module Dude
  module Helpers
    class Command < Thor
      extend Help

      def self.handle_argument_error(command, error, args, arity)
        return super unless refuses?(command)

        words = ['Usage: dude', command.ancestor_name, command.usage]
        Terminal.abort words.compact.join(' ')
      end

      def self.refuses?(command)
        instance_method(command.name).parameters.empty?
      end
    end
  end
end
