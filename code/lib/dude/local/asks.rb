require 'time'
require_relative 'agents'
require_relative 'clean'
require_relative 'minion'
require_relative 'resolver'
require_relative 'restore'
require_relative 'riley'
require_relative 'words'

module Dude
  module Local
    class Asks
      NEWLINE = "\n"
      PASTE = %r{<pasted_content[^>]*>.*?</pasted_content>}m
      PASTE_MARK = '[paste]'
      IMAGE_TAG = /\s*\[Image #\d+\]/
      Ask = Struct.new(:time, :text, :uuid)

      def initialize(input, claude, merge)
        @input = input
        @claude = claude
        @merge = merge
      end

      def call
        return unless path && File.file?(path)

        restore.call.join(NEWLINE)
      end

      private

      def restore
        own = local
        Restore.new(Riley.new(own), old_asks, clean, own)
      end

      def old_asks
        Words.new(path).call.map { |word| to_ask(word) }
          .reject { |ask| @merge.given?(ask) }
          .map { |ask| Ask.new(ask.time, tidy(ask.text), ask.uuid) }
          .reject { |ask| ask.text.empty? }
      end

      def tidy(text)
        text.gsub(PASTE, PASTE_MARK).gsub(IMAGE_TAG, '').strip
      end

      def to_ask(word)
        Ask.new(Time.parse(word[:time]), word[:text], word[:uuid])
      end

      def clean
        Clean.new(Clean.cache(path), minion)
      end

      def minion
        row = agent_row
        known?(row) ? Minion.new(row['name'], row['cwd']) : Minion.new
      end

      def agent_row
        Agents.new.by_session(@input['session_id'])
      rescue Agents::Error
        nil
      end

      def known?(row)
        row && row['name'] && row['cwd']
      end

      def local
        Resolver.new(@input, @claude).path
      end

      def path
        value = @input['transcript_path']
        value && File.expand_path(value)
      end
    end
  end
end
