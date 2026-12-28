require_relative 'program'
require_relative '../refusal'
require_relative '../terminal'

module Dude
  module Launch
    def self.guide(...) = Guide.new(...)

    class Guide
      MISSING = 'no xvcd, run gem install xvcd'

      def initialize(program = Program.new)
        @program = program
      end

      def run
        file = @program.find('xvcd') or raise Refusal, MISSING
        code = @program.run(file)
        Terminal.exit code unless code.zero?
      end
    end
  end
end
