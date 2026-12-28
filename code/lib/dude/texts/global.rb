require_relative '../local/session'
require_relative 'document'

module Dude
  module Texts
    class Global
      FILE = 'CLAUDE.md'

      def initialize(path = File.join(Local::Session.home, FILE))
        @path = path
      end

      def run(words)
        missing = 'failed: no global CLAUDE.md'
        unreadable = 'failed: cannot read the global CLAUDE.md'
        Document.new(@path, missing, unreadable).run(words)
      end

      def section?(words) = Document.new(@path, '', '').found?(words)
    end
  end
end
