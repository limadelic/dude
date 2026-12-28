require_relative '../refusal'
require_relative '../dudes/claude/missing'
require_relative '../terminal'

module Dude
  module Launch
    class Boot
      def initialize(argv, encoding: Encoding)
        @argv = argv
        @encoding = encoding
      end

      def run
        @encoding.default_external = Encoding::UTF_8
        start(yield)
      rescue Interrupt
        Terminal.exit 130
      end

      private

      def start(cli)
        cli.start(words)
      rescue Refusal => e
        Terminal.abort e.message
      rescue Dudes::Claude::Missing => e
        Terminal.abort e.message
      end

      def words = @argv.map { |arg| arg.dup.force_encoding(Encoding::UTF_8) }
    end
  end
end
