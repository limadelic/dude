require_relative '../claude/missing'
require_relative '../hush'
require_relative '../../env'
require_relative '../../homes'
require_relative '../../terminal'
require_relative 'kit'
require_relative 'start'

module Dude
  module Dudes
    def self.creation(...) = Birth.creation(...)

    module Birth
      def self.creation(...) = Creation.new(...)

      class Creation
        def initialize(name, dom, registry, color, kit = Kit.new(registry))
          @name = name
          @dom = dom
          @registry = registry
          @color = color
          @kit = kit
        end

        def call
          clear_twin
          return refuse if choice.taken?(@name)

          @kit.aside(@name) if removed?(@name)
          Hush.run { attempt { make } }
        end

        def name = @name ||= choice.free

        def folder = @dom ? @dom['path'] : Homes.start(Env.here)

        def blocked = choice.twin(name).then { _1 if _1 && choice.taken?(_1) }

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
          claim
          jobs.note
          home.make
          start
          finish
        end

        def claim = @kit.claim(@name, row(nil)) || refuse

        def start
          @id = @kit.start(@name, folder, home.path)
          @kit.add(@name, row(@id))
        end

        def finish
          written = @kit.written?(@id)
          raise Start::Failed, 'the session did not start' unless written

          paint if @color
          place
          Terminal.puts "made: #{@name}"
        end

        def place = @dom && @kit.place(@dom['name'], @name)

        def paint
          return if @kit.paint(@id, @color)

          raise Start::Failed, "#{@name} has no session"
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
          { 'id' => id, **dom_row, 'type' => 'solo', 'home' => home.path }
        end

        def dom_row = @dom ? { 'dom' => @dom['name'] } : {}

        def home = @home ||= @kit.home(folder, @dom&.dig('name'), @name)

        def refuse = failed("#{@name} is there already")

        def failed(text)
          Terminal.puts text
          Terminal.exit 1
        end
      end
    end
  end
end
