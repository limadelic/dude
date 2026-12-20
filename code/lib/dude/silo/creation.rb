require_relative 'home'
require_relative 'roster'
require_relative 'start'
require_relative '../loops/agents'

module Dude
  module Silo
    class Creation
      def initialize(name, dom, registry)
        @name = name
        @dom = dom
        @registry = registry
      end

      def call
        return failed("#{@name} is there already") if taken?

        make
      rescue Start::Failed => e
        home.discard
        failed(e.message)
      end

      private

      def taken?
        @registry.roster.key?(@name) || @registry.removed.include?(@name) ||
          live? || File.exist?(home.path)
      end

      def live?
        Loops::Agents.new.rows('--all').any? { |row| row['name'] == @name }
      end

      def make
        home.make
        id = Start.new(@name, folder, home.path).call
        Roster.new.add('silos', @name, row(id))
        puts "made: #{@name}"
      end

      def row(id)
        { 'id' => id, 'dom' => @dom['name'], 'type' => 'solo' }
          .merge('home' => home.path)
      end

      def home
        @home ||= Home.new(folder, @dom['name'], @name)
      end

      def folder = @dom['path']

      def failed(text)
        puts "failed: #{text}"
        exit 1
      end
    end
  end
end
