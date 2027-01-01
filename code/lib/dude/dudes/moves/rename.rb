require_relative 'rename/family'
require_relative 'rename/folder'
require_relative 'rename/known'
require_relative 'rename/plan'
require_relative 'rename/steps'
require_relative '../../minion/saved'
require_relative '../../terminal'

module Dude
  module Dudes
    module Moves
      class Rename
        Saved = Minion::Saved

        def initialize(
          dudes, new_name, registry, solos: {}, settings: Saved.new
        )
          @dudes = dudes
          @new = new_name
          @known = Known.new(registry)
          @solos = solos
          @settings = settings
        end

        def call
          check
          write
        end

        def check
          return failed("one name for #{@dudes.size} dudes") if @dudes.size != 1

          taken, = family.targets.find { |new, old| @known.taken?(new, old) }
          failed("#{taken} is there already") if taken
          failed("#{@new} is there already") if folder.blocked?
        end

        def write(&block)
          plan = plan_moves
          play(plan.moves)
          settle(&block)
          play([plan.roster])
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

        def plan_moves
          @homes = folder.homes
          Plan.new(family.names, known_ids, @homes, folder.agents, @solos)
        end

        def play(moves) = Steps.new(folder).play(moves)

        def settle
          @settings&.rename_dudes(family.names)
          yield new_home if block_given?
        end

        def new_home
          return if shared_home?

          @homes.fetch(family.home, family.home)
        end

        def known_ids
          family.names.keys.to_h { |old| [old, @known.id(old)] }
        end

        def announce
          family.lines.each { |line| Terminal.puts line }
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
