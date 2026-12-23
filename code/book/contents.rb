require_relative 'line'
require_relative 'sheets'
require_relative 'unit'

module Book
  class Contents
    KINDS = %w[part pattern map glossary index].freeze
    ROWS = 20

    def initialize(units, numbers)
      @units = units
      @numbers = numbers
    end

    def unit
      Unit.new(
        kind: 'contents', id: 'contents', name: nil, left: false,
        pages: pages
      )
    end

    def lines
      listed.map { |unit| line(unit) }.join
    end

    private

    def pages
      Sheets.new(budget: ROWS, blocks: blocks).pages
        .each_with_index.map { |items, index| page(items, index) }
    end

    def page(items, index)
      head = index.zero? ? '<h1>Contents</h1>' : ''
      "#{head}<ul>#{items}</ul>"
    end

    def blocks
      listed.map { |unit| [1, line(unit)] }
    end

    def listed
      @units.select { |unit| KINDS.include?(unit.kind) }
    end

    def line(unit)
      Line.new(
        kind: unit.kind, id: unit.id, name: unit.name,
        number: @numbers[unit.id]
      ).to_s
    end
  end
end
