require_relative 'home_rename'
require_relative '../birth/name_taken'
require_relative '../parentage'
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

          taken = [@new, *changed.values].find { |name| taken?(name) }
          failed("#{taken} is there already") if taken
          failed("#{@new} is there already") if target_exists?
        end

        def write
          ids = names.keys.to_h { |old| [old, id_of(old)] }
          Sleep::Parked.new.rename(names, *folder_moves)
          apply(ids, *folder_moves)
          announce
        end

        def shared_home?
          @rows.any? { |name, row| !names.key?(name) && row['home'] == home }
        end

        private

        def dude = @dudes.first

        def announce
          puts "#{dude.name} is #{@new} now"
          changed.except(dude.name).sort.each do |old, new|
            puts "#{old} is #{new} now"
          end
        end

        def apply(ids, homes, agents)
          names.each do |old, new|
            SessionRename.new(ids[old], new, homes, agents).call
          end
          Roster.new.rename(names, homes)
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
          return unless home && File.exist?(home)

          @folder ||= HomeRename.new(home, names, shared_home?)
        end

        def home
          @rows.dig(dude.name, 'home') || @rows.dig(parent, 'home')
        end

        def parent
          Parentage.new(@rows).parent(dude.name)
        end

        def names
          @names ||= old_names.to_h { |old| [old, renamed(old)] }
        end

        def changed = names.reject { |old, new| old == new }

        def renamed(name)
          return name unless name == dude.name || marked?(name)

          @new + name.delete_prefix(dude.name)
        end

        def old_names
          [dude.name, *all_names.select { |name| fork?(name) }]
        end

        def fork?(name)
          Parentage.new(@rows).parent(name) == dude.name || marked?(name)
        end

        def marked?(name)
          name.start_with?("#{dude.name}#{Parentage::MARK}")
        end

        def all_names
          (@rows.keys + @live.map { |row| row['name'] }).uniq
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
