require_relative 'line_command'
require_relative '../local/todo'

module Dude
  module Helpers
    class TodoCommand < LineCommand
      private

      def owners = names

      def line(owner)
        lines = Dude::Local::Todo.new(path_of(owner)).lines
        "#{owner}\n#{lines.join}" if lines.any?
      end
    end
  end
end
