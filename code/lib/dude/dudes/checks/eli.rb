require_relative '../../eli'

module Dude
  module Dudes
    module Checks
      class Eli
        OK = 'ok eli'
        ERROR = 'eli: '

        def self.text(lines)
          return "bad #{lines.first}" if lines.first.to_s.start_with?(ERROR)

          lines.join("\n")
        end

        def initialize(argv)
          @argv = argv
        end

        def call
          return OK if checked.empty?

          self.class.text(checked)
        end

        private

        def checked = @checked ||= Dude::Eli.check(@argv)
      end
    end
  end
end
