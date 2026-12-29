require_relative '../../loops/agents'
require_relative '../birth/name_taken'
require_relative '../moves/mv_names'
require_relative '../moves/rename'
require_relative '../roster'
require_relative '../../files'
require_relative '../../settings/settings_record'

module Dude
  module Dudes
    class Aside
      class Kit
        include Settings
        include Moves
        NameTaken = Birth::NameTaken
        Agents = Loops::Agents

        Named = Struct.new(:name)

        def initialize(registry, settings: SettingsRecord.new)
          @registry = registry
          @settings = settings
        end

        def live = Agents.new.rows('--all')

        def taken?(name, live)
          NameTaken.new(name, @registry, live).call
        end

        def there?(path) = Files.exist?(path)

        def move(name, free)
          rename = Rename.new(
            [Named.new(name)], free, @registry, settings: @settings
          )
          rename.shared_home?.tap { rename.call }
        end

        def home(name) = MvNames.removed_home(name)

        def retitle(home, name, free)
          MvNames.new(home, name, free).call
        end

        def mark_was(free, name) = Roster.new.mark_was(free, name)
      end
    end
  end
end
