require_relative '../name'
require_relative 'home'
require_relative 'name_taken'
require_relative 'paint'
require_relative 'roster'
require_relative 'start'
require_relative 'transcript_wait'
require_relative '../loops/agents'
require_relative '../dom/move'
require_relative '../dom/sort'
require_relative '../homes'

module Dude
  module Silo
    class Creation
      def initialize(name, dom, registry, color)
        @name = name
        @dom = dom
        @registry = registry
        @color = color
      end

      def call
        @name ||= free_name
        return failed("#{@name} is there already") if taken?(@name)

        build
      end

      def build
        make
      rescue Start::Failed => e
        home.discard
        failed(e.message)
      end

      private

      def free_name
        return Name::DEFAULT unless taken?(Name::DEFAULT)

        (1..).lazy
          .map { |n| "#{Name::DEFAULT}#{n}" }
          .find { |name| !taken?(name) }
      end

      def taken?(name)
        NameTaken.new(name, @registry, rows).call ||
          File.exist?(home_of(name).path)
      end

      def rows = @rows ||= Loops::Agents.new.rows('--all')

      def make
        home.make
        id = Start.new(@name, folder, home.path).call
        Roster.new.add('silos', @name, row(id))
        finish(id)
      end

      def finish(id)
        failed("no transcript for #{@name}") unless TranscriptWait.new(id).call
        place
        puts "made: #{@name}"
        paint(id) if @color
      end

      def place
        return unless @dom

        Dom::Move.new(@dom['name'], @name).call
        Dom::Sort.new(@dom['name']).call
      end

      def paint(id)
        return if Dude::Silo::Paint.new(id, @color).call

        failed("#{@name}: no session")
      end

      def row(id)
        { 'id' => id, **dom_of_row, 'type' => 'solo' }
          .merge('home' => home.path)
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
