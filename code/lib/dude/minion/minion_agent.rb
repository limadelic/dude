module Dude
  class Minion
    class MinionAgent
      BACKGROUND = 'send the minion in the background'
      FORK = 'send a haiku minion, not a fork'
      MODEL = 'send the minion with model haiku'
      FRONT = /\A---\n(.*?)\n---\n/m
      MODEL_LINE = /^model:\s*(\S+)/

      def initialize(input, claude = nil, cwd = nil)
        @input = input
        @claude = claude
        @cwd = cwd
      end

      def reason
        return unless @input.is_a?(Hash)
        return BACKGROUND if @input['run_in_background'] == false
        return FORK if @input['subagent_type'] == 'fork'

        MODEL unless allowed?
      end

      private

      def allowed?
        agent_text.nil? || model_allowed?
      end

      def model_allowed?
        case model_of(@input['model'])
        when 'haiku' then true
        when nil then %w[haiku opus].include?(file_model)
        when 'opus' then file_model == 'opus'
        end
      end

      def file_model
        model_of(agent_text[FRONT, 1]&.[](MODEL_LINE, 1))
      end

      def model_of(id)
        %w[haiku opus].find { id.to_s.include?(_1) } || id
      end

      def agent_text
        path = agent_files.find { File.exist?(_1) }
        path ? File.read(path) : ''
      rescue SystemCallError
        nil
      end

      def agent_files
        name = @input['subagent_type']
        return [] unless name.is_a?(String) && @claude

        project = @cwd && File.join(@cwd, '.claude', 'agents', "#{name}.md")
        [project, File.join(@claude, 'agents', "#{name}.md")].compact
      end
    end
  end
end
