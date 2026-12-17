require 'json'

module Dude
  module Dom
    class List
      def initialize(path = "#{Dir.home}/.claude/skills/silo/silos.json")
        @path = path
      end

      def call
        rows = roster.fetch('doms').map do |name, dom|
          [name, dom['label'], dom['don'] || '-', counts.fetch(name, 0).to_s]
        end
        widths = rows.transpose.map { |column| column.map(&:length).max }
        rows.map { |row| line(row, widths) }.join("\n")
      end

      private

      def line(row, widths)
        row.zip(widths).map { |cell, width| cell.ljust(width) }
          .join('  ').rstrip
      end

      def roster
        @roster ||= JSON.parse(File.read(@path))
      end

      def counts
        roster.fetch('silos', {}).values.map { |silo| silo['dom'] }.tally
      end
    end
  end
end
