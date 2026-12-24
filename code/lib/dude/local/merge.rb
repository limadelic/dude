require_relative 'marker'
require_relative 'stamp'
require_relative 'words'

module Dude
  module Local
    class Merge
      def initialize(transcript)
        @transcript = transcript && File.expand_path(transcript)
      end

      def rows
        fresh.map { |word| row(word) }
      end

      def mark
        return if fresh.empty?

        marker.write(fresh.last[:at])
      end

      private

      def fresh
        @fresh ||= read
      end

      def read
        return [] unless @transcript

        since = marker.time
        Words.new(@transcript).call.map do |word|
          word.merge(at: Time.parse(word[:time]))
        end.select { |word| word[:at] > since }
      end

      def marker
        name = File.basename(@transcript, '.jsonl')
        Marker.new(File.join(File.dirname(@transcript), "#{name}.clean.json"))
      end

      def row(word)
        "#{stamp(word)} #{word[:text]}"
      end

      def stamp(word) = Stamp.new(word[:at].getlocal).call
    end
  end
end
