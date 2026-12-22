require_relative 'line'

module Book
  class PartList
    def initialize(patterns, numbers)
      @patterns = patterns
      @numbers = numbers
    end

    def html
      "<ul>#{@patterns.map { |unit| line(unit) }.join}</ul>"
    end

    private

    def line(unit)
      Line.new(
        kind: unit.kind, id: unit.id, name: unit.name,
        number: @numbers[unit.id]
      ).to_s
    end
  end
end
