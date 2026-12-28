require_relative '../command'
require 'json'
require_relative '../../env'
require_relative '../../local/block'
require_relative '../../local/recap/line'
require_relative '../../local/recap/seat'
require_relative '../../local/gate/guard'
require_relative '../../grammar/sentence_help'
require_relative '../../terminal'
require_relative '../../files'

module Dude
  module Helpers
    def self.recap(...) = Notes.recap(...)

    module Notes
      def self.recap = RecapCommand

      class RecapCommand < Command
        default_task :line

        def initialize(args = [], options = {}, config = {})
          super(args, options, config)
        end

        desc "line", "Print the local file of this session", hide: true
        def line(*words)
          if words.any? || Terminal.input.tty?
            return Terminal.abort(Grammar::SentenceHelp.line('recap'))
          end

          RecapCommand.recap(Terminal.input.read, Env.home)
        rescue StandardError then nil
        end

        desc "guard", "Block writes to another session's local", hide: true
        def guard
          refusal = gate_refusal
          return unless refusal

          Terminal.warn refusal
          Terminal.exit 2
        end

        def self.recap(text, home = Env.home)
          data = hook_data(text)
          show(data, home) if data
        rescue StandardError then nil
        end

        def self.hook_data(text)
          data = JSON.parse(text)
          data if Files.directory?(data['cwd'])
        end

        def self.show(data, home)
          block = Dude::Local::Block.new(data, "#{home}/.claude")
          text = Dude::Local::Recap::Line.new(data, block).call
          Terminal.puts text unless text.to_s.empty?
          seat = Dude::Local::Recap::Seat.new(
            data['session_id'], claude: "#{home}/.claude"
          )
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
          Dude::Local::Gate::Guard.new(data, "#{Env.home}/.claude").refusal
        end
      end
    end
  end
end
