require_relative '../env'
require_relative 'document'

module Dude
  module Texts
    def self.global(...) = Global.new(...)

    class Global
      FILE = 'CLAUDE.md'

      def initialize(path = File.join(Env.claude, FILE))
        @path = path
      end

      def run(words)
        missing = 'no global CLAUDE.md'
        unreadable = 'cannot read the global CLAUDE.md'
        Texts.document(@path, missing, unreadable).run(words)
      end

      def section?(words) = Texts.document(@path, '', '').found?(words)
    end
  end
end
