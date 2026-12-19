require_relative 'selection'

module Dude
  module Helpers
    module MinusFirst
      def start(args = ARGV, config = {})
        return super unless args.first&.match?(/\A-(?!-|h\z)/)

        abort "Usage: dude #{Selection.syntax('silos')}"
      end
    end
  end
end
