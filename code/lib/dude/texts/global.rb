require_relative '../local/session'
require_relative 'document'

module Dude
  module Texts
    def self.global(...) = Global.new(...)

    class Global
      FILE = 'CLAUDE.md'

      def initialize(path = File.join(Local.the_session.home, FILE))
        @path = path
      end

      def run(words)
        missing = 'no global CLAUDE.md'
        unreadable = 'cannot read the global CLAUDE.md'
        Document.new(@path, missing, unreadable).run(words)
      end

      def section?(words) = Document.new(@path, '', '').found?(words)
    end
  end
end
