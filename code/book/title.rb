require_relative 'unit'

module Book
  class Title
    def initialize(name, edition)
      @name = name
      @edition = edition
    end

    def unit
      Unit.new(
        kind: 'title', id: 'title', name: nil, left: false, pages: [html]
      )
    end

    private

    def html
      <<~HTML
        <h1>#{@name.title}</h1>
        <p>a living book</p>
        <p>Edition #{@edition}</p>
      HTML
    end
  end
end
