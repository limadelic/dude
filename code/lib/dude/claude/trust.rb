require_relative 'failure/failed'
require_relative 'agents'
require_relative '../shell'
require_relative '../terminal'

module Dude
  module Claude
    class Trust
      Failed = Failure::Failed

      def self.terminal? = Terminal.input.tty? && Terminal.output.tty?

      def initialize(unset, arguments, chdir, refusal)
        @unset = unset
        @arguments = arguments
        @chdir = chdir
        @refusal = refusal
      end

      def call
        before = ids
        asked = Shell.run(@unset, 'claude', *@arguments, chdir: @chdir)
        raise Failed, @refusal unless asked

        "backgrounded · #{job(before)}"
      end

      private

      def ids = rows.map { |row| row['id'] }

      def job(before)
        fresh = rows.find do |row|
          row['name'] == name && !before.include?(row['id'])
        end
        fresh&.fetch('id')
      end

      def name
        index = @arguments.index('--name')
        index && @arguments[index + 1]
      end

      def rows = Agents.new.rows('--all')
    end
  end
end
