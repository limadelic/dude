require 'open3'
require_relative 'claude'

module Dude
  module Dudes
    class Message
      def initialize(name, text)
        @name = name
        @text = text
      end

      def call
        out, status = Open3.capture2e(
          'zsh', '-ic', 'azor "$1" "$2"', 'azor', @name, @text
        )
        out.force_encoding(Encoding::UTF_8)
        raise Claude::Failed, Claude.last_line(out) unless status.success?
      end
    end
  end
end
