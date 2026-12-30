require_relative '../resolver'
require_relative 'index'

module Dude
  module Local
    module Section
      class Block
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
end
