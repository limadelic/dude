require_relative 'program'
require_relative '../refusal'

module Dude
  module Launch
    class Guide
      MISSING = 'no xvcd, run gem install xvcd'

      def initialize(program = Program.new)
        @program = program
      end

      def run
        file = @program.find('xvcd') or raise Refusal, MISSING
        code = @program.run(file)
        exit code unless code.zero?
      end
    end
  end
end
