require_relative '../home'
require_relative '../choice'
require_relative '../aside'
require_relative '../paint'
require_relative '../roster'
require_relative 'start'
require_relative '../claude/missing'
require_relative 'transcript_wait'
require_relative '../hush'
require_relative '../../loops/agents'
require_relative '../../dom/jobs/move'
require_relative '../../dom/jobs/sort'
require_relative '../../homes'

module Dude
  module Dudes
    module Birth
      class Creation
        def initialize(name, dom, registry, color)
          @name = name
          @dom = dom
          @registry = registry
          @color = color
        end

        def call
          @name ||= choice.free
          clear_twin
          return failed("#{@name} is there already") if choice.taken?(@name)

          Aside.new(@name, @registry).call if removed?(@name)
          Hush.run { attempt { make } }
        end

        def name = @name ||= choice.free

        def folder = @dom ? @dom['path'] : Homes.start(Dir.pwd)

        def taken? = choice.taken?(name)

        def blocked = choice.twin(name).then { _1 if _1 && choice.taken?(_1) }

        def moved
          old = choice.twin(name) || (name if removed?(name))
          old && [old, Aside.free_name(old, @registry, [])]
        end

        private

        def clear_twin
          return failed("#{blocked} is there already") if blocked

          Aside.new(choice.twin(@name), @registry).call if choice.twin(@name)
        end

        def choice = @choice ||= Choice.new(@registry, live, @dom, folder)

        def removed?(name) = @registry.removed.include?(name)

        def attempt
          yield
        rescue StandardError, SignalException => e
          quit(e)
        end

        def live = Loops::Agents.new.rows('--all')

        def make
          @before = agent_ids
          home.make
          reserve
          start
          finish
        end

        def reserve = Roster.new.add('silos', @name, row(nil))

        def start
          @id = Start.new(@name, folder, home.path).call
          Roster.new.add('silos', @name, row(@id))
        end

        def finish
          waited = TranscriptWait.new(@id).call
          raise Start::Failed, "no transcript for #{@name}" unless waited

          paint if @color
          place
          puts "made: #{@name}"
        end

        def place
          return unless @dom

          Dom::Jobs::Move.new(@dom['name'], @name).call
          Dom::Jobs::Sort.new(@dom['name']).call
        end

        def paint
          return if Dude::Dudes::Paint.new(@id, @color).call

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

        def drop_row = Roster.new.drop('silos', @name)

        def drop_home = home.discard

        def drop_jobs
          fresh_jobs.each do |job|
            %w[stop rm].each { |verb| quietly(verb, job) }
          end
        end

        def fresh_jobs
          return [] unless @before

          live.select { |row| mine?(row) }.map { |row| row['id'] }
        rescue Claude::Missing
          []
        end

        def mine?(row) = row['name'] == @name && !@before.include?(row['id'])

        def agent_ids = live.map { |row| row['id'] }

        def quietly(*arguments)
          Claude.run(*arguments)
        rescue Claude::Failed, Claude::Missing
          nil
        end

        def row(id)
          { 'id' => id, **dom_of_row, 'type' => 'solo', 'home' => home.path }
        end

        def dom_of_row = @dom ? { 'dom' => @dom['name'] } : {}

        def home = @home ||= Home.new(folder, @dom&.dig('name'), @name)

        def failed(text)
          puts "failed: #{text}"
          exit 1
        end
      end
    end
  end
end
