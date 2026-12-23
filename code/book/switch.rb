module Book
  class Switch
    CLASSIC = '<path d="M3 5.5c3-1.5 6-1.5 9 1 3-2.5 6-2.5 9-1V19' \
      'c-3-1-6-1-9 1-3-2-6-2-9-1z"/><path d="M12 6.5V20"/>'.freeze
    MATRIX = '<path d="M4 7l5 5-5 5"/><path d="M12 18h8"/>'.freeze

    def html
      <<~HTML
        <nav class="themes" aria-label="Theme">
        #{button('classic', CLASSIC)}#{button('matrix', MATRIX)}
        </nav>
      HTML
    end

    private

    def button(name, paths)
      label = name.capitalize
      pressed = name == 'classic'
      %(<button type="button" data-pick="#{name}") +
        %( aria-label="#{label}" title="#{label}") +
        %( aria-pressed="#{pressed}">#{icon(paths)}</button>)
    end

    def icon(paths)
      %(<svg width="22" height="22" viewBox="0 0 24 24" fill="none") +
        %( stroke="currentColor" stroke-width="1" stroke-linecap="round") +
        %( stroke-linejoin="round" aria-hidden="true">#{paths}</svg>)
    end
  end
end
