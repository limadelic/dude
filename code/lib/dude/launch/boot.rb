require_relative '../refusal'
require_relative '../dudes/claude/missing'
require_relative '../terminal'

module Dude
  def self.launch = Launch

  module Launch
    def self.boot = Boot

    class Boot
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
      rescue Dudes.missing => e
        Terminal.abort e.message
      end

      def words = @argv.map { |arg| arg.dup.force_encoding('UTF-8') }
    end
  end
end
