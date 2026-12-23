module Book
  class Switch
    def html
      <<~HTML
        <nav class="themes" aria-label="Theme">
        #{button('classic')}#{button('matrix')}
        </nav>
      HTML
    end

    private

    def button(name)
      label = name.capitalize
      %(<button type="button" data-pick="#{name}") +
        %( aria-label="#{label}" title="#{label}"></button>)
    end
  end
end
