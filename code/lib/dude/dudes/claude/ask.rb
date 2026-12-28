require_relative '../../loops/agents'
require_relative '../../shell'
require_relative '../../terminal'

module Dude
  module Dudes
    class Claude
      class Ask
        UNSET = {
          'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil
        }.freeze

        def self.terminal?(input = Terminal.input, output = Terminal.output)
          input.tty? && output.tty?
        end

        def initialize(arguments, chdir, refusal, shell = Shell)
          @arguments = arguments
          @chdir = chdir
          @refusal = refusal
          @shell = shell
        end

        def call
          before = ids
          asked = @shell.run(UNSET, 'claude', *@arguments, chdir: @chdir)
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

        def rows = Loops::Agents.new.rows('--all')
      end
    end
  end
end
