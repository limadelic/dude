require_relative 'command'
require 'json'
require_relative '../local/line'
require_relative '../local/guard'
require_relative '../sentence_help'

module Dude
  module Helpers
    class RecapCommand < Command
      default_task :line

      desc "line", "Print the local file of this session", hide: true
      def line(*words)
        return abort(SentenceHelp.line('recap')) if words.any? || $stdin.tty?

        RecapCommand.recap(STDIN.read)
      rescue StandardError then nil
      end

      desc "guard", "Block writes to another session's local", hide: true
      def guard
        refusal = guarded_refusal
        return unless refusal

        warn refusal
        exit 2
      end

      def self.recap(text)
        data = hook_data(text)
        show(data) if data
      rescue StandardError then nil
      end

      def self.hook_data(text)
        data = JSON.parse(text)
        data if data.is_a?(Hash) && home_dir?(data['cwd'])
      rescue JSON::ParserError
        nil
      end

      def self.show(data)
        block = Dude::Local::Block.new(data, claude_home)
        text = Dude::Local::Line.new(data, block).call
        puts text unless text.to_s.empty?
        $stdout.flush
      end

      def self.home_dir?(cwd)
        cwd.is_a?(String) && File.directory?(cwd)
      end

      def self.claude_home = "#{Dir.home}/.claude"

      private

      def guarded_refusal
        return if $stdin.tty?

        data = RecapCommand.hook_data(STDIN.read)
        data && Dude::Local::Guard.new(data, RecapCommand.claude_home).refusal
      rescue StandardError
        nil
      end
    end
  end
end
