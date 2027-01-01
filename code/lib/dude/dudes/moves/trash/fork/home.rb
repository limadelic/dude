require_relative '../../../../files'
require_relative '../../../birth/forks/local_path'
require_relative '../../../roster/folders'
require_relative '../../../parentage'
require_relative '../../../roster/reader'

module Dude
  module Dudes
    module Moves
      class Trash
        module Fork
          class Home
            Parentage = Dudes::Parentage
            Folders = Dudes::Roster::Folders
            Reader = Dudes::Roster::Reader
            LocalPath = Dudes::Birth::Forks::LocalPath
            MARK = Parentage::MARK
            ROOT = 'CLAUDE.local.md'

            def initialize(name, registry = nil)
              @parent, @fork = name.split(MARK, 2)
              @registry = registry
            end

            def source
              folders.find { Files.exist?(LocalPath.path(_1, @fork)) }
            end

            def target
              folders.find { Files.exist?(File.join(_1, ROOT)) } ||
                folders.first
            end

            def gone? = roster[@parent].nil?

            private

            def folders
              row = Parentage.new(roster).row_of(@parent)
              return [] unless row

              Folders.new(@parent, row, registry).all
            end

            def roster = registry.roster

            def registry = @registry ||= Reader.new.tap(&:load)
          end
        end
      end
    end
  end
end
