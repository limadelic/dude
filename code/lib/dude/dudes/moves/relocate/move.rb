require_relative '../../../homes'
require_relative 'merge'
require_relative '../../sleep/parked'
require_relative '../../roster'
require_relative '../session_rename'

module Dude
  module Dudes
    module Moves
      module Relocate
        class Move
          def initialize(name, dom, registry)
            @name = name
            @dom_path = registry.doms.dig(dom, 'path')
            @registry = registry
          end

          def call
            return unless moves?

            Merge.new(old, new).call
            repoint
            Roster.new.rehome('silos', group, new)
          end

          private

          def row = @registry.roster[@name]

          def old = row&.dig('home')

          def new = Homes.make(@dom_path, @name)

          def repoint
            Sleep::Parked.new.rename(group.to_h { [_1, _1] }, homes, {})
            group.each do |name|
              SessionRename.new(id_of(name), name, homes, {}, lines: false).call
            end
          end

          def homes = { old => new }

          def id_of(name) = @registry.roster[name]['id']

          def moves?
            old && !row.key?('fork') && !old.start_with?("#{@dom_path}/") && own?
          end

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
