require 'erb'
require_relative 'line'

module Book
  class Drawer
    REFERENCE = %w[map glossary].freeze
    HOME = '<path d="M3 11 12 4l9 7"/><path d="M5.5 9.5V20h13V9.5"/>' \
      '<path d="M10 20v-5h4v5"/>'.freeze
    INDEX = '<path d="M4 6h2M9 6h11M4 12h2M9 12h11M4 18h2M9 18h11"/>'.freeze

    def initialize(units, numbers)
      @units = units
      @numbers = numbers
    end

    def html
      <<~HTML
        <aside id="drawer" hidden>
        <div class="scrim"></div>
        <button type="button" aria-expanded="false"
          aria-controls="drawer_panel" aria-label="Contents and index">
          <span></span><span></span><span></span></button>
        <nav id="drawer_panel" tabindex="-1">
        <div class="icons">
        <a href="#cover" aria-label="Cover" title="Cover">#{icon(HOME)}</a>
        <a href="##{index_id}" aria-label="Index" title="Index">#{icon(INDEX)}</a>
        </div>
        <div class="list">#{groups}#{reference}</div>
        </nav>
        </aside>
      HTML
    end

    private

    def icon(paths)
      %(<svg width="22" height="22" viewBox="0 0 24 24" fill="none") +
        %( stroke="currentColor" stroke-width="1" stroke-linecap="round") +
        %( stroke-linejoin="round" aria-hidden="true">#{paths}</svg>)
    end

    def index_id
      @units.find { |unit| unit.kind == 'index' }.id
    end

    def groups
      @units.slice_before { |unit| unit.kind == 'part' }
        .select { |run| run.first.kind == 'part' }
        .map { |(part, *rest)| group(part, rest) }.join
    end

    def group(part, rest)
      entries = rest.take_while { |unit| unit.kind == 'pattern' }
      %(<section class="group"><h2><a href="##{part.id}">) +
        %(#{ERB::Util.html_escape(part.name)}</a></h2><ul>#{lines(entries)}</ul></section>)
    end

    def reference
      units = @units.select { |unit| REFERENCE.include?(unit.kind) }
      %(<section class="group"><ul>#{lines(units)}</ul></section>)
    end

    def lines(units)
      units.map { |unit| Line.of(unit, @numbers).to_s }.join
    end
  end
end
