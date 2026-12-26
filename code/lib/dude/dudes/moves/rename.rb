require_relative 'rename/family'
require_relative 'rename/folder'
require_relative 'rename/known'
require_relative '../sleep/parked'
require_relative '../roster'
require_relative 'session_rename'

module Dude
  module Dudes
    module Moves
      class Rename
        def initialize(dudes, new_name, registry)
          @dudes = dudes
          @new = new_name
          @known = Known.new(registry)
        end

        def call
          check
          write
        end

        def check
          return failed("one name for #{@dudes.size} dudes") if @dudes.size != 1

          taken = family.targets.find { |name| taken?(name) }
          failed("#{taken} is there already") if taken
          failed("#{@new} is there already") if folder.blocked?
        end

        def write
          ids = family.names.keys.to_h { |old| [old, @known.id(old)] }
          homes, agents = folder.homes, folder.agents
          Sleep::Parked.new.rename(family.names, homes, agents)
          apply(ids, homes, agents)
          announce
        end

        def shared_home?
          family.shared?
        end

        private

        def dude = @dudes.first

        def family
          @family ||= Family.new(dude.name, @new, @known.rows, @known.live)
        end

        def announce
          family.lines.each { |line| puts line }
        end

        def apply(ids, homes, agents)
          family.names.each do |old, new|
            SessionRename.new(ids[old], new, homes, agents).call
          end
          Roster.new.rename(family.names, homes)
          folder.call
        end

        def taken?(name)
          @known.taken?(name, dude.name)
        end

        def folder
          @folder ||= Folder.new(family.home, family.names, family.shared?)
        end

        def failed(text)
          puts "failed: #{text}"
          exit 1
        end
      end
    end
  end
end
