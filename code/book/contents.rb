require_relative 'line'
require_relative 'unit'

module Book
  class Contents
    KINDS = %w[part pattern map glossary index].freeze

    def initialize(units, numbers)
      @units = units
      @numbers = numbers
    end

    def unit
      Unit.new(
        kind: 'contents', id: 'contents', name: nil, left: false,
        pages: [html]
      )
    end

    def lines
      listed.map { |unit| line(unit) }.join
    end

    private

    def html
      "<h1>Contents</h1><ul>#{lines}</ul>"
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
