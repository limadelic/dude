require_relative 'home_rename'
require_relative 'rename/family'
require_relative '../birth/name_taken'
require_relative '../sleep/parked'
require_relative '../roster'
require_relative 'session_rename'
require_relative '../../loops/agents'
require_relative '../../helpers/lookup'

module Dude
  module Dudes
    module Moves
      class Rename
        def initialize(dudes, new_name, registry)
          @dudes = dudes
          @new = new_name
          @registry = registry
          @rows = registry.retired.known_rows
          @live = Loops::Agents.new.rows('--all')
        end

        def call
          check
          write
        end

        def check
          return failed("one name for #{@dudes.size} dudes") if @dudes.size != 1

          taken = family.targets.find { |name| taken?(name) }
          failed("#{taken} is there already") if taken
          failed("#{@new} is there already") if target_exists?
        end

        def write
          ids = family.names.keys.to_h { |old| [old, id_of(old)] }
          Sleep::Parked.new.rename(family.names, *folder_moves)
          apply(ids, *folder_moves)
          announce
        end

        def shared_home?
          family.shared?
        end

        private

        def dude = @dudes.first

        def family = @family ||= Family.new(dude.name, @new, @rows, @live)

        def announce
          family.lines.each { |line| puts line }
        end

        def apply(ids, homes, agents)
          family.names.each do |old, new|
            SessionRename.new(ids[old], new, homes, agents).call
          end
          Roster.new.rename(family.names, homes)
          folder&.call
        end

        def taken?(name)
          Birth::NameTaken.new(name, @registry, others).call
        end

        def others
          @live.reject { |row| row['sessionId'] == id_of(dude.name) }
        end

        def target_exists?
          folder_moves.first.values.any? { |path| File.exist?(path) }
        end

        def folder_moves
          return [{}, {}] unless folder

          [folder.homes, folder.agents]
        end

        def folder
          return unless family.home && File.exist?(family.home)

          @folder ||= HomeRename.new(family.home, family.names, family.shared?)
        end

        def id_of(name)
          row = @rows.fetch(name, {})
          return row['id'] if row['removed']

          Helpers::Lookup.new(@live).id(name, row)
        end

        def failed(text)
          puts "failed: #{text}"
          exit 1
        end
      end
    end
  end
end
