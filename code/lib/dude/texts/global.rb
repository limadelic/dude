require_relative '../local/session'
require_relative 'document'

module Dude
  module Texts
    class Global
      FILE = 'CLAUDE.md'

      def run(words)
        missing = 'no global CLAUDE.md'
        unreadable = 'cannot read the global CLAUDE.md'
        Document.new(path, missing, unreadable).run(words)
      end

      def section?(words) = Document.new(path, '', '').found?(words)

      private

      def path = File.join(Local::Session.home, FILE)
    end
  end
end
