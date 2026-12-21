require_relative 'folder'
require_relative 'index'
require_relative 'resolver'
require_relative 'section'
require_relative 'text'

module Dude
  module Local
    class Locals
      def initialize(core, silos)
        @core = core
        @silos = silos
      end

      def call
        return unless folder && File.directory?(folder)

        text = Text.read(path)
        updated = replaced(text.lines).join
        File.write(path, updated) unless updated == text
      end

      private

      def folder
        @folder ||= Folder.new(@core).path
      end

      def path
        File.join(folder, Resolver::ROOT)
      end

      def replaced(lines)
        section = Section.new(lines, Index::HEADING)
        return [*block, *lines] unless section.start

        lines[section.start...section.stop] = block
        lines
      end

      def block
        return [] if rows.empty?

        ["## #{Index::HEADING}\n", "\n", *rows, "\n"]
      end

      def rows
        @silos.values.filter_map do |row|
          next unless row['parent'] == @core && !row['removed']

          "- #{row['fork']}: #{Resolver.fork_path(folder, row['fork'])}\n"
        end
      end
    end
  end
end
