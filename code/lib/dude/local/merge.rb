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
      end

      def fresh_times
        fresh.map { |word| Time.parse(word[:time]) }
      end

      def rows(budget)
        printed = within(fresh, budget)
        @newest = printed.last && printed.last[:time]
        printed.map { |word| row(word) }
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
        words.take_while do |word|
          (used += Size.of(row(word)) + 1) <= budget
        end
      end

      def marker = Marker.new(Clean.cache(@transcript))

      def row(word)
        "#{Stamp.new(Time.parse(word[:time]).localtime).call} #{word[:text]}"
      end
    end
  end
end
