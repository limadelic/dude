require_relative '../dudes/parentage'
require_relative '../dudes/roster/reader'
require_relative '../dudes/roster/folders'
require_relative '../files'

module Dude
  module Local
    class Folder
      Folders = Dudes::Roster::Folders
      Reader = Dudes::Roster::Reader
      Parentage = Dudes::Parentage

      ROOT = 'CLAUDE.local.md'

      def initialize(name, registry = nil, known: false)
        @name = name
        @registry = registry
        @known = known
      end

      def path
        return unless listed?

        dirs = folders(owner)
        dirs.find { |dir| exist?(dir) } || dirs.first
      end

      def listed?
        !row.nil?
      end

      private

      def owner
        Parentage.new(roster).parent(@name) || @name
      end

      def row
        Parentage.new(roster).row_of(owner)
      end

      def exist?(dir)
        Files.exist?(File.join(dir, ROOT))
      end

      def folders(owner)
        Folders.new(owner, row, registry).all
      end

      def roster
        @known ? registry.known_rows : registry.roster
      end

      def registry
        @registry ||= Reader.new.tap(&:load)
      end
    end
  end
end
