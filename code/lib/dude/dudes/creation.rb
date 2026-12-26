require_relative '../name'
require_relative 'home'
require_relative 'name_taken'
require_relative 'aside'
require_relative 'paint'
require_relative 'roster'
require_relative 'start'
require_relative 'claude/missing'
require_relative 'transcript_wait'
require_relative '../loops/agents'
require_relative '../dom/move'
require_relative '../dom/sort'
require_relative '../homes'

module Dude
  module Dudes
    class Creation
      def initialize(name, dom, registry, color)
        @name = name
        @dom = dom
        @registry = registry
        @color = color
      end

      def call
        @name ||= free_name
        return failed("#{other_case} is there already") if other_case
        return failed("#{@name} is there already") if taken?(@name)

        Aside.new(@name, @registry).call if removed?(@name)
        attempt { make }
      end

      private

      def free_name
        return Name::DEFAULT unless taken?(Name::DEFAULT)

        (1..).lazy
          .map { |n| "#{Name::DEFAULT}#{n}" }
          .find { |name| !taken?(name) }
      end

      def taken?(n)
        return Aside.taken?(n, @registry, rows, home_of(n)) if removed?(n)

        NameTaken.new(n, @registry, rows).call ||
          File.exist?(home_of(n).path)
      end

      def other_case = NameTaken.new(@name, @registry, rows).stored

      def removed?(name) = @registry.removed.include?(name)

      def attempt
        yield
      rescue StandardError, Interrupt => e
        quit(e)
      end

      def rows = @rows ||= live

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

        Dom::Move.new(@dom['name'], @name).call
        Dom::Sort.new(@dom['name']).call
      end

      def paint
        return if Dude::Dudes::Paint.new(@id, @color).call

        raise Start::Failed, "#{@name}: no session"
      end

      def quit(error)
        undo
        raise error if error.is_a?(Claude::Missing)

        failed(error.is_a?(Interrupt) ? 'interrupted' : error.message)
      end

      def undo
        drop_jobs
      ensure
        Roster.new.drop('silos', @name)
        home.discard
      end

      def drop_jobs
        fresh_jobs.each { |job| %w[stop rm].each { |verb| quietly(verb, job) } }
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

      def home = @home ||= home_of(@name)

      def home_of(name) = Home.new(folder, @dom&.dig('name'), name)

      def folder = @dom ? @dom['path'] : Homes.start(Dir.pwd)

      def failed(text)
        puts "failed: #{text}"
        exit 1
      end
    end
  end
end
