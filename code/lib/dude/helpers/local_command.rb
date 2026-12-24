require 'thor'
require 'json'
require_relative '../local/line'
require_relative '../local/guard'

module Dude
  module Helpers
    class LocalCommand < Thor
      default_task :line

      desc "line", "Print the local file of this session"
      def line
        data = input
        show(data) if data
      rescue StandardError then nil
      end

      desc "guard", "Block writes to another session's local"
      def guard
        refusal = guarded_refusal
        return unless refusal

        warn refusal
        exit 2
      end

      private

      def show(data)
        block = Dude::Local::Block.new(
          data, claude_home, Dude::Helpers.registry.roster
        )
        text = Dude::Local::Line.new(data, block).call
        puts text unless text.to_s.empty?
        $stdout.flush
      end

      def guarded_refusal
        data = input
        data && Dude::Local::Guard.new(data, claude_home).refusal
      rescue StandardError
        nil
      end

      def input
        data = JSON.parse(STDIN.read)
        data if data.is_a?(Hash) && home?(data['cwd'])
      rescue JSON::ParserError
        nil
      end

      def home?(cwd)
        cwd.is_a?(String) && File.directory?(cwd)
      end

      def claude_home
        "#{Dir.home}/.claude"
      end
    end
  end
end
