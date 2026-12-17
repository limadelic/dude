require_relative 'resolver'

module Dude
  module Local
    class Guard
      WRITERS = /(?<![\d&])>|\btee\b|\bsed\s+-i|\bmv\b|\bcp\b|\b(?:ruby|node)\b/
      TOKEN = %r{[^\s'"`;|&<>()]*CLAUDE\.local[^\s'"`;|&<>()]*}
      LOCAL = /\ACLAUDE\.local.*\.md\z/

      def initialize(input, claude)
        @input = input
        @claude = claude
      end

      def refusal
        own = Resolver.new(@input, @claude).path
        target = targets.find { |path| real(path) != real(own) }
        "Blocked: you can only write your own local: #{own}. " \
          "Send the line to the silo that owns #{target}." if target
      end

      private

      def targets
        paths
          .map { |path| File.expand_path(path, @input['cwd']) }
          .select { |path| LOCAL.match?(File.basename(path)) }
      end

      def paths
        tool = @input['tool_input'] || {}
        case @input['tool_name']
        when 'Bash' then bash_paths(tool['command'].to_s)
        when 'Edit', 'Write', 'MultiEdit' then [tool['file_path']]
        when 'NotebookEdit' then [tool['notebook_path']]
        else []
        end.compact
      end

      def bash_paths(command)
        WRITERS.match?(command) ? command.scan(TOKEN) : []
      end

      def real(path)
        return File.realpath(path) if File.exist?(path)

        File.join(File.realpath(File.dirname(path)), File.basename(path))
      rescue Errno::ENOENT
        path
      end
    end
  end
end
