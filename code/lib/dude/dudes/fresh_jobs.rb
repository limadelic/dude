require_relative 'claude'
require_relative '../loops/agents'

module Dude
  module Dudes
    class FreshJobs
      Agents = Loops::Agents

      def self.live = Agents.new.rows('--all')

      def self.ids = live.map { |row| row['id'] }

      def initialize(name, before)
        @name = name
        @before = before
      end

      def drop
        fresh.each { |job| %w[stop rm].each { |verb| quietly(verb, job) } }
      end

      private

      def fresh
        self.class.live.select { |row| mine?(row) }.map { |row| row['id'] }
      rescue Claude.missing
        []
      end

      def mine?(row) = row['name'] == @name && !@before.include?(row['id'])

      def quietly(*arguments)
        Claude.run(*arguments)
      rescue Claude.failed, Claude.missing
        nil
      end
    end
  end
end
