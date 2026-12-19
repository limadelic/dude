require 'time'
require_relative 'clean'
require_relative 'marker'
require_relative 'size'
require_relative 'stamp'
require_relative 'words'

module Dude
  module Local
    class Merge
      def initialize(transcript)
        @transcript = transcript && File.expand_path(transcript)
        @given = []
      end

      def rows(budget)
        @given = within(fresh, budget)
        @newest = @given.last && @given.last[:time]
        @given.map { |word| row(word) }
      end

      def given?(ask)
        @given.any? do |word|
          Time.parse(word[:time]) == ask.time || twin?(word, ask)
        end
      end

      def mark
        return unless @newest

        marker.write(Time.parse(@newest))
      end

      private

      def fresh
        return [] unless @transcript

        since = marker.time
        Words.new(@transcript).call.select do |word|
          Time.parse(word[:time]) > since
        end
      end

      def within(words, budget)
        used = 0
        kept = words.take_while { |word| (used += cost(word)) <= budget }
        return kept if kept.any? || words.empty?

        cut(words.first, budget)
      end

      def cut(word, budget)
        text = Size.cut(word[:text], budget - Size.of(stamp(word)) - 2)
        text.empty? ? [] : [word.merge(text: text)]
      end

      def twin?(word, ask)
        word[:source] == 'queued' && word[:text] == ask.text &&
          (ask.time - Time.parse(word[:time])).abs <= Words::WINDOW
      end

      def cost(word) = Size.of(row(word)) + 1

      def marker = Marker.new(Clean.cache(@transcript))

      def row(word)
        "#{stamp(word)} #{word[:text]}"
      end

      def stamp(word) = Stamp.new(Time.parse(word[:time]).localtime).call
    end
  end
end
