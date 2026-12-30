require_relative '../refusal'
require_relative '../claude/failure/missing'
require_relative '../terminal'

module Dude
  module Launch
    class Boot
      Missing = Claude::Failure::Missing

      def initialize(argv, encoding: Encoding)
        @argv = argv
        @encoding = encoding
      end

      def run
        @encoding.default_external = 'UTF-8'
        start(yield)
      rescue Interrupt
        Terminal.exit 130
      end

      private

      def start(cli)
        cli.start(words)
      rescue Refusal => e
        Terminal.abort e.message
      rescue Missing => e
        Terminal.abort e.message
      end

      def words = @argv.map { |arg| arg.dup.force_encoding('UTF-8') }
    end
  end
end
