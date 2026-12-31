require_relative 'cards'
require_relative 'scripts'
require_relative 'unquoted'
require_relative '../../dudes/talk/loops/guard'
require_relative '../../dudes/talk/loops/stop'

module Dude
  class Minion
    module Bash
      class Loops
        WORD = Bash::Cards::WORD
        Guard = Dudes::Talk::Loops::Guard
        REFUSAL = Guard::REFUSAL
        Stop = Dudes::Talk::Loops::Stop
        LOOP = /\A\s*(?:(?!set\b)\S+\s+)?loops?\b/i
        OFF = /\b(?:off|rm)\b/
        RUN = %r{(?:\A|[;&|(`\n])\s*(?:(?:#{WORD})\s+)*(?:\S*/)?}
        DUDE = %r{#{RUN}dude\b([^;&|()`\n]*)}

        def initialize(data, human)
          @data = data
          @human = human
        end

        def reason
          REFUSAL if stop? && !ordered?
        end

        private

        def stop?
          return false unless @data['tool_name'] == 'Bash'

          text.scan(DUDE).flatten.any? { LOOP.match?(_1) && OFF.match?(_1) }
        end

        def text
          raw = @data.dig('tool_input', 'command').to_s
          [raw, Scripts.of(raw)].map { Unquoted.new(it).call }.join("\n")
        end

        def ordered?
          found = @human.last
          found && Stop.ordered?(found)
        end
      end
    end
  end
end
