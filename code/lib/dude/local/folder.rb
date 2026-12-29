require_relative '../dudes/parentage'
require_relative '../transcript/dude_registry'
require_relative '../dom/don_name'
require_relative '../homes'
require_relative '../files'
require_relative 'location'

module Dude
  module Local
    class Folder
      DonName = Dom::DonName
      DudeRegistry = Transcript::DudeRegistry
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
        roster.key?(owner)
      end

      private

      def owner
        Parentage.new(roster).parent(@name) || @name
      end

      def exist?(dir)
        Files.exist?(File.join(dir, ROOT))
      end

      def folders(owner)
        row = roster[owner]
        dom = expanded_dom(row['dom'])
        [*order(owner, row, dom)].compact
      end

      def expanded_dom(name)
        path = doms.dig(name, 'path')
        Location.new(nil).expand(path) if path
      end

      def order(owner, row, dom)
        return idol(row, owner, dom) if row['type'] == 'idol'
        return [row['home'], *dude(dom, owner), dom] if don?(owner, row)

        [row['home'], *dude(dom, owner)]
      end

      def idol(row, owner, dom)
        return [row['home']] unless owner.start_with?("#{row['dom']}.")

        role = owner.split('.').last
        [*dude(dom, role), *dude(dom, "#{row['dom']}.#{role}")]
      end

      def don?(owner, row)
        return false unless row['dom']

        DonName.new(row['dom'], registry).call == owner
      end

      def dude(dom, name)
        Homes.all(dom, name) if dom
      end

      def roster
        @known ? registry.known_rows : registry.roster
      end

      def doms
        registry.doms
      end

      def registry
        @registry ||= DudeRegistry.new.tap(&:load)
      end
    end
  end
end
