module Book
  class Switch
    def initialize(classic: nil, matrix: nil)
      @classic = classic
      @matrix = matrix
    end

    def html
      <<~HTML
        <nav class="themes" aria-label="Theme">
        #{button('classic', @classic)}#{button('matrix', @matrix)}
        </nav>
      HTML
    end

    private

    def button(name, picture)
      label = name.capitalize
      %(<button type="button" data-pick="#{name}") +
        %( aria-label="#{label}" title="#{label}">) +
        %(<img src="#{picture}" alt=""></button>)
    end
  end
end
