require 'thor'
require_relative 'help'

module Dude
  module Helpers
    class Command < Thor
      extend Help

      NO_WORD = %w[unpub abide]

      def self.group = nil

      def self.handle_argument_error(command, error, args, arity)
        return super unless refuses?(command)

        abort ['Usage: dude', group, command.usage].compact.join(' ')
      end

      def self.refuses?(command)
        instance_method(command.name).parameters.empty? &&
          !NO_WORD.include?(command.name)
      end
    end
  end
end
