require 'set'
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
        @times = Set.new
        @queued = {}
      end

      def rows(budget)
        groups = group(fresh)
        kept = fitting(groups, budget)
        return overflow(groups.first, budget) if kept.empty? && groups.any?

        give(kept.flatten, kept.flatten)
      end

      def given?(ask)
        time = ask.time
        @times.include?(time) || twin?(ask.text, time)
      end

      def mark
        return unless @newest

        marker.write(@newest)
      end

      private

      def fresh
        return [] unless @transcript

        since = marker.time
        Words.new(@transcript).call.map do |word|
          word.merge(at: Time.parse(word[:time]))
        end.select { |word| word[:at] > since }
      end

      def group(words)
        words.chunk_while { |earlier, word| earlier[:at] == word[:at] }.to_a
      end

      def fitting(groups, budget)
        used = 0
        groups.take_while do |group|
          (used += group.sum { |word| cost(word) }) <= budget
        end
      end

      def overflow(group, budget)
        shown = fill(group, budget)
        give(shown.empty? ? [] : group, shown)
      end

      def fill(group, budget)
        kept = whole(group, budget)
        rest = group[kept.size]
        return kept unless rest

        kept + [part(rest, budget - kept.sum { |word| cost(word) })].compact
      end

      def whole(words, budget)
        used = 0
        words.take_while { |word| (used += cost(word)) <= budget }
      end

      def part(word, left)
        text = Size.cut(word[:text], left - Size.of(stamp(word)) - 2)
        word.merge(text: text) unless text.empty?
      end

      def give(given, shown)
        remember(given)
        @newest = shown.last&.fetch(:at)
        shown.map { |word| row(word) }
      end

      def remember(words)
        @times = Set.new(words.map { |word| word[:at] })
        @queued = words.select { |word| word[:source] == 'queued' }
          .group_by { |word| word[:text] }
      end

      def twin?(text, time)
        @queued.fetch(text, []).any? do |word|
          (time - word[:at]).abs <= Words::WINDOW
        end
      end

      def cost(word) = Size.of(row(word)) + 1

      def marker = Marker.new(Clean.cache(@transcript))

      def row(word)
        "#{stamp(word)} #{word[:text]}"
      end

      def stamp(word) = Stamp.new(word[:at].getlocal).call
    end
  end
end
