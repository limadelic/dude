require_relative 'section'

module Book
  class Layout
    def initialize(units)
      @units = units
      @number = 0
      @numbers = {}
      @sections = []
    end

    def html
      @units.each { |unit| place(unit) }
      [endpaper('left'), *@sections, (endpaper('right') if @number.even?)]
        .compact.join("\n")
    end

    def numbers
      html
      @numbers
    end

    private

    def place(unit)
      blank if unit.left && (@number + 1).odd?
      unit.pages.each_with_index { |body, index| put(unit, index, body) }
    end

    def put(unit, index, body)
      section = Section.new(
        number: take_number, id: page_id(unit, index),
        kind: unit.kind, body: body
      )
      add(section)
      terms(body, section.number)
    end

    def terms(body, number)
      body.scan(/<dt id="([^"]+)"/) { |(id)| @numbers[id] = number }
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
      @numbers[section.id] = section.number
      @sections << section.to_s
    end

    def endpaper(side)
      %(<section class="page #{side} endpaper"></section>)
    end

    def take_number
      @number += 1
    end

    def page_id(unit, index)
      index.zero? ? unit.id : "#{unit.id}_#{index + 1}"
    end
  end
end
