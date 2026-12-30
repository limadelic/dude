require_relative '../../../claude/agents'
require_relative '../../birth/name_taken'
require_relative '../mv_names'
require_relative '../rename'
require_relative '../../roster'
require_relative '../../../minion/saved'

module Dude
  module Dudes
    module Moves
      class Aside
        class Kit
          include Moves
          NameTaken = Birth::NameTaken
          Agents = Claude::Agents
          Saved = Minion::Saved

          Named = Struct.new(:name)

          def initialize(registry, settings: Saved.new)
            @registry = registry
            @settings = settings
          end

          def live = Agents.new.rows('--all')

          def taken?(name, live)
            NameTaken.new(name, @registry, live).call
          end

          def move(name, free)
            rename = Rename.new(
              [Named.new(name)], free, @registry, settings: @settings
            )
            rename.shared_home?.tap { rename.call }
          end

          def retitle(home, name, free)
            MvNames.new(home, name, free).call
          end

          def mark_was(free, name) = Roster.new.mark_was(free, name)
        end
      end
    end
  end
end
