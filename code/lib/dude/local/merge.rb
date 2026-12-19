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
          (used += cost_of(group)) <= budget
        end
      end

      def overflow(group, budget)
        at = cut_at(group, budget)
        shown = at ? fill(group, at, budget) : []
        return give([], []) if shown.empty?

        give(group, shown, group[at])
      end

      def cut_at(group, budget)
        (0...group.size).select do |index|
          cost_of(group.first(index)) + notice_cost(group[index]) <= budget
        end.last
      end

      def fill(group, at, budget)
        left = budget - cost_of(group.first(at)) - notice_cost(group[at])
        group.first(at) + [part(group[at], left)].compact
      end

      def part(word, left)
        text = Size.cut(word[:text], left - Size.of(stamp(word)) - 2)
        word.merge(text: text) unless text.empty?
      end

      def give(given, shown, rest = nil)
        remember(given)
        @newest = shown.last&.fetch(:at)
        rows = shown.map { |word| row(word) }
        return rows unless rest

        rows + [line(rest)]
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

      def cost_of(words) = words.sum { |word| cost(word) }

      def notice_cost(word) = Size.of(line(word)) + 1

      def line(word) = "cut: read the rest in #{@transcript}, at #{word[:time]}"

      def marker = Marker.new(Clean.cache(@transcript))

      def row(word)
        "#{stamp(word)} #{word[:text]}"
      end

      def stamp(word) = Stamp.new(word[:at].getlocal).call
    end
  end
end
