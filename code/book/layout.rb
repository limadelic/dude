require_relative 'section'

module Book
  class Layout
    def initialize(units)
      @units = units
      @number = 0
      @sections = []
    end

    def html
      @units.each { |unit| place(unit) }
      @sections.join("\n")
    end

    private

    def place(unit)
      blank if unit.left && (@number + 1).odd?
      unit.pages.each_with_index do |body, index|
        add(
          Section.new(
            number: take_number, id: page_id(unit, index),
            kind: unit.kind, body: body
          )
        )
      end
    end

    def blank
      add(
        Section.new(
          number: take_number, id: "#{@last_id}_blank",
          kind: 'blank'
        )
      )
    end

    def add(section)
      @last_id = section.id
      @sections << section.to_s
    end

    def take_number
      @number += 1
    end

    def page_id(unit, index)
      index.zero? ? unit.id : "#{unit.id}_#{index + 1}"
    end
  end
end
