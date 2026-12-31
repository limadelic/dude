require_relative 'items'

module Dude
  module Local
    module Section
      class GlobalPart
        def initialize(words, local, global)
          @words = words
          @local = local
          @global = global
        end

        def lines
          return [] unless @global.section?(@words, whole: true)

          rules.reject { |group| taken.include?(key(group.first)) }.flatten
        end

        private

        def rules
          _, body = @global.take(@words)
          Items.new(body).items
        end

        def taken = Items.new(@local).items.map { |group| key(group.first) }

        def key(line) = line.delete_prefix('- ').split(':').first.to_s.strip
      end
    end
  end
end
