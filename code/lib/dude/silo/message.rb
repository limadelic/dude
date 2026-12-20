module Dude
  module Silo
    class Message
      def initialize(name, text)
        @name = name
        @text = text
      end

      def call
        system('zsh', '-ic', 'azor "$1" "$2"', 'azor', @name, @text)
      end
    end
  end
end
