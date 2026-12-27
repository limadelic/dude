require_relative '../command'
require 'json'
require_relative '../../local/block'
require_relative '../../local/recap/line'
require_relative '../../local/gate/guard'
require_relative '../../grammar/sentence_help'

module Dude
  module Helpers
    module Notes
      class RecapCommand < Command
        default_task :line

        def initialize(
          args = [], options = {}, config = {},
          home: Dir.home, stdin: $stdin
        )
          super(args, options, config)
          @home = home
          @stdin = stdin
        end

        desc "line", "Print the local file of this session", hide: true
        def line(*words)
          return abort(Grammar::SentenceHelp.line('recap')) if words.any? ||
            @stdin.tty?

          RecapCommand.recap(@stdin.read, @home)
        rescue StandardError then nil
        end

        desc "guard", "Block writes to another session's local", hide: true
        def guard
          refusal = guarded_refusal
          return unless refusal

          warn refusal
          exit 2
        end

        def self.recap(text, home = Dir.home)
          data = hook_data(text)
          show(data, home) if data
        rescue StandardError then nil
        end

        def self.hook_data(text)
          data = JSON.parse(text)
          data if data.is_a?(Hash) && home_dir?(data['cwd'])
        rescue JSON::ParserError
          nil
        end

        def self.show(data, home)
          block = Dude::Local::Block.new(data, "#{home}/.claude")
          text = Dude::Local::Recap::Line.new(data, block).call
          puts text unless text.to_s.empty?
          $stdout.flush
        end

        def self.home_dir?(cwd)
          cwd.is_a?(String) && File.directory?(cwd)
        end

        private

        def guarded_refusal
          return if @stdin.tty?

          data = RecapCommand.hook_data(@stdin.read)
          data && refusal_for(data)
        rescue StandardError
          nil
        end

        def refusal_for(data)
          Dude::Local::Gate::Guard.new(data, "#{@home}/.claude").refusal
        end
      end
    end
  end
end
