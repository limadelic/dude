require_relative 'rename/family'
require_relative 'rename/folder'
require_relative 'rename/known'
require_relative 'rename/plan'
require_relative 'rename/steps'
require_relative '../../settings/settings_record'
require_relative '../../terminal'

module Dude
  module Dudes
    def self.rename(...) = Moves.rename(...)

    module Moves
      def self.rename(...) = Rename.new(...)

      class Rename
        include Settings

        def initialize(
          dudes, new_name, registry, settings: SettingsRecord.new
        )
          @dudes = dudes
          @new = new_name
          @known = Known.new(registry)
          @settings = settings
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
          homes, agents = folder.homes, folder.agents
          moves = Plan.new(family.names, known_ids, homes, agents).moves
          Steps.new(folder).play(moves)
          @settings&.rename_dudes(family.names)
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

        def known_ids
          family.names.keys.to_h { |old| [old, @known.id(old)] }
        end

        def announce
          family.lines.each { |line| Terminal.puts line }
        end

        def taken?(name)
          @known.taken?(name, dude.name)
        end

        def folder
          @folder ||= Folder.new(family.home, family.names, family.shared?)
        end

        def failed(text)
          Terminal.puts text
          Terminal.exit 1
        end
      end
    end
  end
end
