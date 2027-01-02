require_relative '../../place'
require_relative '../../dom/jobs/place'
require_relative 'merge'
require_relative '../../sleep/parked'
require_relative '../../roster'
require_relative '../session_rename'

module Dude
  module Dudes
    module Moves
      module Relocate
        class Move
          Parked = Sleep::Parked
          DomPlace = Dudes::Dom::Jobs::Place

          def initialize(
            name, dom, registry, merge: Merge,
            parked: Parked.new, roster: Roster.new, rename: SessionRename
          )
            @name = name
            @dom_path = registry.doms.dig(dom, 'path')
            @registry = registry
            @merge, @parked, @roster, @rename = merge, parked, roster, rename
          end

          def call
            return unless moves?

            @merge.new(old, new).call
            repoint
            @roster.rehome('dudes', group, new)
          end

          private

          def row = @registry.roster[@name]

          def old = row&.dig('home')

          def new = Place.make(@dom_path, @name)

          def repoint
            @parked.rename(group.to_h { [_1, _1] }, homes, {})
            group.each do |name|
              @rename.new(id_of(name), name, homes, {}, lines: false).call
            end
          end

          def homes = { old => new }

          def id_of(name) = @registry.roster[name]['id']

          def moves?
            old && !row.key?('fork') && !in_dom? && own?
          end

          def in_dom? = DomPlace.inside?(old, homes_root)

          def homes_root = @dom_path == Env.home ? Env.claude : @dom_path

          def own?
            @registry.roster.none? do |name, dude|
              dude['home'] == old && !group.include?(name)
            end
          end

          def group = @group ||= [@name, *forks]

          def forks
            @registry.roster.filter_map do |name, dude|
              name if dude['parent'] == @name
            end
          end
        end
      end
    end
  end
end
