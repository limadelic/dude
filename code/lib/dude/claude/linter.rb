require 'eli'

Elint = Eli unless defined?(Elint)

module Dude
  module Claude
    class Linter
      include Elint

      def self.lint(argv) = CLI.new(argv).run
    end
  end
end
