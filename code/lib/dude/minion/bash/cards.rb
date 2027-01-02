require_relative 'scripts'
require_relative 'unquoted'
require_relative '../../dudes/parentage'

module Dude
  class Minion
    module Bash
      class Cards
        MARK = Dudes::Parentage::MARK
        WORK = /\bgh\s+((-R|--repo)(\s+|=)\S+\s+)?(issue|project)\s+[\w-]/
        WORD = /
          \w+=\S* | do | then | else | if | while | until | ! | \{ |
          time | env | command | exec | nohup |
          xargs(?:\s+-\S+(?:\s+(?:\d+|\{\}))?)*
        /x
        RUN = /(?:\A|[;&|(`\n])\s*(?:(?:#{WORD})\s+)*#{WORK}/

        def initialize(owner, name, data)
          @owner = owner
          @name = name
          @data = data
        end

        def reason
          return unless @owner && work?
          return if mine?

          "cards are for @#{@owner}, type dude #{@owner} WORDS"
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
          texts = [command, Scripts.of(command)]
          texts.any? { RUN.match?(Unquoted.new(_1).call) }
        end

        def mine? = @name == @owner || @name.start_with?("#{@owner}#{MARK}")

        def field(key)
          input = @data['tool_input']
          input.is_a?(Hash) ? input[key].to_s : ''
        end
      end
    end
  end
end
