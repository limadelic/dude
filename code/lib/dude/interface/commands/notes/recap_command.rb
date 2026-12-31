require_relative '../../help/command'
require 'json'
require_relative '../../../env'
require_relative '../../../local/block'
require_relative '../../../local/recap/line'
require_relative '../../../local/recap/seat'
require_relative '../../../local/gate/guard'
require_relative '../../grammar/sentence_help'
require_relative '../../../terminal'
require_relative '../../../files'

module Dude
  module Interface
    module Commands
      module Notes
        Command = Help::Command
        class RecapCommand < Command
          Grammar = Interface::Grammar
          include Grammar
          include Local
          include Local::Recap
          Guard = Local::Gate::Guard

          default_task :line

          desc "line", "Print the local file of this session", hide: true
          def line(*words)
            if words.any? || Terminal.input.tty?
              return Terminal.abort(SentenceHelp.line('recap'))
            end

            RecapCommand.recap(Terminal.input.read)
          rescue StandardError then nil
          end

          desc "guard", "Block writes to another session's local", hide: true
          def guard
            refusal = gate_refusal
            return unless refusal

            Terminal.warn refusal
            Terminal.exit 2
          end

          def self.recap(text)
            data = hook_data(text)
            show(data) if data
          rescue StandardError then nil
          end

          def self.hook_data(text)
            data = JSON.parse(text)
            data if Files.directory?(data['cwd'])
          end

          def self.show(data)
            block = Block.new(data, Env.claude)
            text = Line.new(data, block).call
            Terminal.puts text unless text.to_s.empty?
            seat = Seat.new(data['session_id'], claude: Env.claude)
            seat.call
          end

          private

          def gate_refusal
            return if Terminal.input.tty?

            data = RecapCommand.hook_data(Terminal.input.read)
            data && refusal_for(data)
          rescue StandardError
            nil
          end

          def refusal_for(data)
            Guard.new(data, Env.claude).refusal
          end
        end
      end
    end
  end
end
