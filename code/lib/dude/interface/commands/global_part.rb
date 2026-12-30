require_relative 'notes/global'

module Dude
  module Interface
    module Commands
      class GlobalPart
        Global = Notes::Global

        def initialize(words, local, global = Global.new)
          @words = words
          @local = local
          @global = global
        end

        def lines
          return [] unless @global.section?(@words, whole: true)

          rules.reject { |line| taken.include?(key(line)) }
        end

        private

        def rules
          _, body = @global.take(@words)
          items(body)
        end

        def taken = items(@local).map { |line| key(line) }

        def items(lines) = lines.select { |line| line.start_with?('- ') }

        def key(line) = line.delete_prefix('- ').split(':').first.to_s.strip
      end
    end
  end
end
