require_relative '../refusal'
require_relative '../dudes/claude/missing'

module Dude
  module Launch
    class Boot
      def initialize(argv, shell: Kernel, encoding: Encoding)
        @argv = argv
        @shell = shell
        @encoding = encoding
      end

      def run
        @encoding.default_external = Encoding::UTF_8
        start(yield)
      rescue Interrupt
        @shell.exit 130
      end

      private

      def start(cli)
        cli.start(words)
      rescue Refusal => e
        @shell.abort e.message
      rescue Dudes::Claude::Missing => e
        @shell.abort "failed: #{e.message}"
      end

      def words = @argv.map { |arg| arg.dup.force_encoding(Encoding::UTF_8) }
    end
  end
end
