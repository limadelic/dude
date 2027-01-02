require_relative '../refusal'
require_relative '../claude/failure/missing'
require_relative '../claude/failure/no_access'
require_relative '../terminal'

module Dude
  module Start
    class Boot
      Missing = Claude::Failure::Missing
      NoAccess = Claude::Failure::NoAccess
      Denied = NoAccess::DENIED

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
      rescue Refusal, Missing => e
        Terminal.abort e.message
      rescue *Denied => e
        Terminal.abort NoAccess.new(e).message
      end

      def words = @argv.map { |arg| arg.dup.force_encoding('UTF-8') }
    end
  end
end
