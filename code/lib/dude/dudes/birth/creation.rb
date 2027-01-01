require_relative '../../claude/failure/missing'
require_relative '../../claude/failure/no_access'
require_relative '../../files'
require_relative 'hush'
require_relative '../../env'
require_relative '../place'
require_relative '../../terminal'
require_relative '../home'
require_relative 'jobs'
require_relative 'kit'
require_relative 'start'
require_relative 'start_folder'

module Dude
  module Dudes
    module Birth
      class Creation
        Failed = Start::Failed
        Missing = Claude::Failure::Missing
        NoAccess = Claude::Failure::NoAccess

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

          clear_old
          return refuse if Home.taken?(home.path)

          Hush.run { attempt { make } }
        end

        def name = @name ||= choice.free

        def folder
          @dom ? StartFolder.dom_folder(@dom) : Place.start(Env.here)
        end

        def home_folder = @dom ? @dom['path'] : folder

        def blocked = choice.twin(name).then { _1 if _1 && choice.taken?(_1) }

        private

        def clear_twin
          return failed("#{blocked} is there already") if blocked

          @kit.aside(choice.twin(@name)) if choice.twin(@name)
        end

        def choice = @choice ||= @kit.choice(@dom, home_folder)

        def clear_old
          @kit.trash(@name) if removed?(@name)
        end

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
          raise Failed, 'the session did not start' unless written

          paint
          place
          Terminal.puts "made: #{@name}"
        end

        def place = @dom && @kit.place(@dom['name'], @name)

        def paint
          color = @color || @kit.idol_color(@name)
          return unless color
          return if @kit.paint(@id, color)

          raise Failed, "#{@name} has no session"
        end

        def quit(error)
          undo
          raise error if error.is_a?(Missing)

          failed(text(error))
        end

        def text(error)
          return 'interrupted' if error.is_a?(SignalException)
          return NoAccess.new(error).message if NoAccess.denied?(error)

          error.message
        end

        def undo
          Hush.quiet
          Hush.each(%i[drop_row drop_home drop_jobs]) { send(_1) }
        end

        def drop_row = @kit.drop(@name)

        def drop_home = home.discard

        def drop_jobs = jobs.drop

        def jobs = @jobs ||= Jobs.new(@name)

        def row(id)
          { 'id' => id, **dom_row, 'type' => 'solo', 'home' => home.path }
        end

        def dom_row = @dom ? { 'dom' => @dom['name'] } : {}

        def home = @home ||= Home.new(home_folder, @dom&.dig('name'), @name)

        def refuse = failed("#{@name} is there already")

        def failed(text)
          Terminal.puts text
          Terminal.exit 1
        end
      end
    end
  end
end
