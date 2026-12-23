require 'erb'

module Book
  class Line
    def self.of(unit, numbers)
      new(
        kind: unit.kind, id: unit.id, name: unit.name,
        number: numbers[unit.id]
      )
    end

    def initialize(kind:, id:, name:, number:)
      @kind = kind
      @id = id
      @name = name
      @number = number
    end

    def to_s
      %(<li class="#{@kind}"><a href="##{@id}">) +
        %(<span class="name">#{ERB::Util.html_escape(@name)}</span>) +
        %(<span class="number">#{@number}</span></a></li>)
    end
  end
end
