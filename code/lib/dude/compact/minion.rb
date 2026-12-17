require 'tmpdir'

module Dude
  class Compact
    class Minion
      AGENTS = File.join('.claude', 'agents')
      ENV_OFF = %w[env -u ANTHROPIC_MODEL -u CLAUDE_CODE_SUBAGENT_MODEL]
      COMMAND = [*ENV_OFF, 'claude', '-p']
      MODEL = %w[--model haiku --tools]
      MARKDOWN = /\.md\z/
      FORK = /\s*⑂\s*(.+)\z/
      DOM = /\A[^.]+\./

      attr_reader :home

      def initialize(name = nil, home = nil)
        @name = name
        @home = home || Dir.tmpdir
      end

      def command
        [*COMMAND, *agent, *MODEL, '']
      end

      private

      def agent
        sub = sub_name
        sub ? ['--agent', sub] : []
      end

      def sub_name
        return unless @name

        base = @name.sub(FORK, '').sub(DOM, '')
        files = agent_files.map { |file| file.delete_suffix('.md') }
        return base if files.include?(base)

        files.first if files.one?
      end

      def agent_files
        Dir.children(File.join(@home, AGENTS)).grep(MARKDOWN)
      rescue SystemCallError
        []
      end
    end
  end
end
