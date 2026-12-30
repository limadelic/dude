require_relative '../../env'
require_relative 'boundary'
require_relative 'lock'
require_relative 'marker'
require_relative 'words'

module Dude
  module Local
    module Recap
      class Merge
        def initialize(transcript, lock = Lock)
          @lock = lock
          @transcript = transcript && Env.expand(transcript)
        end

        def rows
          fresh.map { |word| row(word) }
        end

        def mark
          return if fresh.empty?

          marker.write(fresh.last[:at])
        end

        def locked(local, &block)
          return yield unless @transcript

          @lock.new(@lock.key(local)).call(&block)
        end

        private

        def fresh
          @fresh ||= read
        end

        def read
          return [] unless @transcript

          since = marker.time || Boundary.new(@transcript).time
          Words.new(@transcript).call.map do |word|
            word.merge(at: Time.parse(word[:time]))
          end.select { |word| since.nil? || word[:at] > since }
        end

        def marker
          Marker.new("#{stem}.json")
        end

        def stem
          name = File.basename(@transcript, '.jsonl')
          File.join(File.dirname(@transcript), "#{name}.clean")
        end

        def row(word)
          head, *rest = word[:text].lines(chomp: true)
          lines = ["- #{head}", *rest.map { |line| "  #{line}" }]
          "#{lines.join("\n")}\n"
        end
      end
    end
  end
end
