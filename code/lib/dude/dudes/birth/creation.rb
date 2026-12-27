require_relative '../claude/missing'
require_relative '../hush'
require_relative '../../homes'
require_relative 'kit'
require_relative 'start'

module Dude
  module Dudes
    module Birth
      class Creation
        def initialize(name, dom, registry, color, kit = Kit.new(registry))
          @name = name
          @dom = dom
          @registry = registry
          @color = color
          @kit = kit
        end

        def call
          @name ||= choice.free
          clear_twin
          return failed("#{@name} is there already") if choice.taken?(@name)

          @kit.aside(@name) if removed?(@name)
          Hush.run { attempt { make } }
        end

        def name = @name ||= choice.free

        def folder = @dom ? @dom['path'] : Homes.start(Dir.pwd)

        def taken? = choice.taken?(name)

        def blocked = choice.twin(name).then { _1 if _1 && choice.taken?(_1) }

        def moved
          old = choice.twin(name) || (name if removed?(name))
          old && [old, @kit.spare(old)]
        end

        private

        def clear_twin
          return failed("#{blocked} is there already") if blocked

          @kit.aside(choice.twin(@name)) if choice.twin(@name)
        end

        def choice = @choice ||= @kit.choice(@dom, folder)

        def removed?(name) = @registry.removed.include?(name)

        def attempt
          yield
        rescue StandardError, SignalException => e
          quit(e)
        end

        def make
          jobs.note
          home.make
          reserve
          start
          finish
        end

        def reserve = @kit.add(@name, row(nil))

        def start
          @id = @kit.start(@name, folder, home.path)
          @kit.add(@name, row(@id))
        end

        def finish
          written = @kit.written?(@id)
          raise Start::Failed, "no transcript for #{@name}" unless written

          paint if @color
          place
          puts "made: #{@name}"
        end

        def place = @dom && @kit.place(@dom['name'], @name)

        def paint
          return if @kit.paint(@id, @color)

          raise Start::Failed, "#{@name}: no session"
        end

        def quit(error)
          undo
          raise error if error.is_a?(Claude::Missing)

          failed(error.is_a?(SignalException) ? 'interrupted' : error.message)
        end

        def undo
          Hush.quiet
          Hush.each(%i[drop_row drop_home drop_jobs]) { send(_1) }
        end

        def drop_row = @kit.drop(@name)

        def drop_home = home.discard

        def drop_jobs = jobs.drop

        def jobs = @jobs ||= @kit.jobs(@name)

        def row(id)
          { 'id' => id, **dom_of_row, 'type' => 'solo', 'home' => home.path }
        end

        def dom_of_row = @dom ? { 'dom' => @dom['name'] } : {}

        def home = @home ||= @kit.home(folder, @dom&.dig('name'), @name)

        def failed(text)
          puts "failed: #{text}"
          exit 1
        end
      end
    end
  end
end
