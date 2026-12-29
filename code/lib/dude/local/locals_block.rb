require_relative 'index'
require_relative 'resolver'

module Dude
  module Local
    class LocalsBlock
      HEADING = Index::HEADING

      def initialize(core, dudes, folder)
        @core = core
        @dudes = dudes
        @folder = folder
      end

      def lines
        return [] if rows.empty?

        ["## #{HEADING}\n", "\n", *rows, "\n"]
      end

      private

      def rows
        @dudes.values.filter_map do |row|
          next unless row['parent'] == @core && !row['removed']

          "- #{row['fork']}: #{Resolver.fork_path(@folder, row['fork'])}\n"
        end
      end
    end
  end
end
