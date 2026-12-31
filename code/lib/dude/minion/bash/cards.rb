require_relative 'unquoted'

module Dude
  class Minion
    module Bash
      class Cards
        WORK = /\bgh\s+((-R|--repo)(\s+|=)\S+\s+)?(issue|project)\s+[\w-]/
        WORD = /
          \w+=\S* | do | then | else | if | while | until | ! | \{ |
          time | env | command | exec | nohup |
          xargs(?:\s+-\S+(?:\s+(?:\d+|\{\}))?)*
        /x
        RUN = /(?:\A|[;&|(`\n])\s*(?:(?:#{WORD})\s+)*#{WORK}/
        SCRIPT = /
          \b(?:ba|z)?sh\s+(?:-\S+\s+)*-\w*c\w*\s+
          (?:"((?:\\.|[^"\\])*)"|'([^']*)')
        /x

        def initialize(owner, name, data)
          @owner = owner
          @name = name
          @data = data
        end

        def reason
          return unless @owner && work?
          return if mine?

          "cards are for @#{@owner}, send it to them"
        end

        private

        def work?
          case @data['tool_name']
          when 'Bash' then bash?(field('command'))
          when 'Agent' then WORK.match?(field('prompt'))
          else false
          end
        end

        def bash?(command)
          [command, scripts(command)].any? { RUN.match?(Unquoted.new(it).call) }
        end

        def scripts(command)
          command.scan(SCRIPT).map { it.compact.first }.join("\n")
        end

        def mine? = @name == @owner || @name.start_with?("#{@owner} ⑂ ")

        def field(key)
          input = @data['tool_input']
          input.is_a?(Hash) ? input[key].to_s : ''
        end
      end
    end
  end
end
