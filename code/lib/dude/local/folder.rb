require_relative '../silo/parentage'
require_relative '../transcript/silo_registry'
require_relative '../dom/don_name'

module Dude
  module Local
    class Folder
      ROOT = 'CLAUDE.local.md'

      def initialize(name, registry = nil)
        @name = name
        @registry = registry
      end

      def path
        return unless listed?

        dirs = folders(owner)
        dirs.find { |dir| exist?(dir) } || dirs.first
      end

      def listed?
        roster.key?(owner)
      end

      def other_paths
        names = roster.keys.reject { |key| key == @name || fork?(key) }
        names.filter_map { |key| local_of(Folder.new(key, registry).path) }
      end

      private

      def local_of(dir)
        File.join(dir, ROOT) if dir
      end

      def fork?(key)
        Dude::Silo::Parentage.new(roster).fork?(key)
      end

      def owner
        Dude::Silo::Parentage.new(roster).parent(@name) || @name
      end

      def exist?(dir)
        File.exist?(File.join(dir, ROOT))
      end

      def folders(owner)
        row = roster[owner]
        dom = doms.dig(row['dom'], 'path')
        [*order(owner, row, dom)].compact
      end

      def order(owner, row, dom)
        return idol(row, owner, dom) if row['type'] == 'idol'
        return [row['home'], silo(dom, owner), dom] if don?(owner, row)

        [row['home'], silo(dom, owner)]
      end

      def idol(row, owner, dom)
        return [row['home']] unless owner.start_with?("#{row['dom']}.")

        role = owner.split('.').last
        [silo(dom, role), silo(dom, "#{row['dom']}.#{role}")]
      end

      def don?(owner, row)
        return false unless row['dom']

        Dude::Dom::DonName.new(row['dom'], registry).call == owner
      end

      def silo(dom, name)
        File.join(dom, '.claude', 'silos', name) if dom
      end

      def roster
        registry.roster
      end

      def doms
        registry.doms
      end

      def registry
        @registry ||= Dude::Transcript::SiloRegistry.new.tap(&:load)
      end
    end
  end
end
