require_relative 'contents'
require_relative 'index'

module Book
  class Drawer
    def initialize(units, terms, numbers)
      @contents = Contents.new(units, numbers)
      @index = Index.new(units, terms, numbers)
    end

    def html
      <<~HTML
        <aside id="drawer" hidden>
        <div class="scrim"></div>
        <button type="button" aria-expanded="false"
          aria-controls="drawer_panel" aria-label="Contents and index">
          <span></span><span></span><span></span></button>
        <nav id="drawer_panel" tabindex="-1">
        <h2>Contents</h2><ul>#{@contents.lines}</ul>
        <h2>Index</h2>#{@index.sections}
        </nav>
        </aside>
      HTML
    end
  end
end
