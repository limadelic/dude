require_relative 'line_command'
require_relative '../local/body'
require_relative '../sentence'

module Dude
  module Helpers
    class SectionCommand < LineCommand
      private

      def owners = names

      def names = Selection.new(@words, @registry).silo_names

      def line(owner)
        lines = Dude::Local::Body.new(path_of(owner), verb).lines
        "#{owner}\n#{lines.join}" if lines.any?
      end

      def verb = Dude::Sentence.new(@words).command
    end
  end
end
