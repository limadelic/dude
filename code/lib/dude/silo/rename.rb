require_relative 'home_rename'
require_relative 'name_taken'
require_relative 'parentage'
require_relative 'parked'
require_relative 'roster'
require_relative 'session_rename'
require_relative '../loops/agents'

module Dude
  module Silo
    class Rename
      def initialize(silos, new_name, registry)
        @silos = silos
        @new = new_name
        @registry = registry
        @rows = registry.retired.known_rows
        @live = Loops::Agents.new.rows('--all')
      end

      def call
        check
        Parked.new.rename(names, *folder_moves)
        apply(*folder_moves)
        puts "#{silo.name} is #{@new} now"
      end

      private

      def silo = @silos.first

      def check
        return failed("one name for #{@silos.size} dudes") if @silos.size != 1

        taken = [@new, *changed.values].find { |name| taken?(name) }
        failed("#{taken} is there already") if taken
        failed("#{@new} is there already") if target_exists?
      end

      def apply(homes, agents)
        names.each do |old, new|
          SessionRename.new(id_of(old), new, homes, agents).call
        end
        Roster.new.rename(names, homes)
        folder&.call
      end

      def taken?(name)
        NameTaken.new(name, @registry, @live).call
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

        @folder ||= HomeRename.new(home, names)
      end

      def home
        @rows.dig(silo.name, 'home') || @rows.dig(parent, 'home')
      end

      def parent
        Parentage.new(@rows).parent(silo.name)
      end

      def names
        @names ||= old_names.to_h { |old| [old, renamed(old)] }
      end

      def changed = names.reject { |old, new| old == new }

      def renamed(name)
        return name unless name == silo.name || marked?(name)

        @new + name.delete_prefix(silo.name)
      end

      def old_names
        [silo.name, *all_names.select { |name| fork?(name) }]
      end

      def fork?(name)
        Parentage.new(@rows).parent(name) == silo.name || marked?(name)
      end

      def marked?(name)
        name.start_with?("#{silo.name}#{Parentage::MARK}")
      end

      def all_names
        (@rows.keys + @live.map { |row| row['name'] }).uniq
      end

      def id_of(name)
        return @rows[name]['id'] if @rows.key?(name)

        @live.find { |row| row['name'] == name }['sessionId']
      end

      def failed(text)
        puts "failed: #{text}"
        exit 1
      end
    end
  end
end
