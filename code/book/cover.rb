module Book
  class Cover
    PROMPT = '<p class="prompt">$ ' \
      '<span class="cursor" aria-hidden="true"></span></p>'.freeze

    def initialize(name, portrait = nil, square = nil)
      @name = name
      @portrait = portrait
      @square = square
    end

    def front
      <<~HTML
        <section class="page cover" id="cover">
        <svg width="0" height="0" style="position:absolute" aria-hidden="true"><defs><linearGradient id="gold" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#fbe7a8"/><stop offset=".45" stop-color="#d9b467"/><stop offset=".7" stop-color="#9a7230"/><stop offset="1" stop-color="#e6c57e"/></linearGradient><g id="orn"><path d="M3 37 V14 Q3 3 14 3 H37" fill="none" stroke="url(#gold)" stroke-width="1.6" stroke-linecap="round"/><path d="M11 12 Q17 4 24 9 Q20 15 14 13" fill="none" stroke="url(#gold)" stroke-width="1.4" stroke-linecap="round"/><path d="M3 -1 L6.5 3 L3 7 L-.5 3Z" fill="url(#gold)"/></g></defs></svg>
        <span class="band b1" aria-hidden="true"></span>
        <span class="band b2" aria-hidden="true"></span>
        <span class="band b3" aria-hidden="true"></span>
        <span class="band b4" aria-hidden="true"></span>
        <div class="rule r1" aria-hidden="true"></div>
        <div class="rule r2" aria-hidden="true"></div>
        <svg class="orn o1" viewBox="0 0 40 40" aria-hidden="true"><use href="#orn"/></svg>
        <svg class="orn o2" viewBox="0 0 40 40" aria-hidden="true"><use href="#orn"/></svg>
        <svg class="orn o3" viewBox="0 0 40 40" aria-hidden="true"><use href="#orn"/></svg>
        <svg class="orn o4" viewBox="0 0 40 40" aria-hidden="true"><use href="#orn"/></svg>
        <div class="text">
        <h1>#{@name.title}</h1>
        <p>#{@name.subtitle}</p>
        <div class="emboss"><div class="art" role="img" aria-label="The Dude in gold"></div></div>
        #{PROMPT}
        </div>
        <div class="byline">#{coin}#{square}<p class="by">#{@name.by}</p></div></section>
      HTML
    end

    def back
      <<~HTML
        <section class="page back" id="back"><div class="rule r1" aria-hidden="true"></div><div class="rule r2" aria-hidden="true"></div><div class="text">
        <p>🎳</p>
        <p>The book is alive and grows.</p>
        #{PROMPT}
        </div></section>
      HTML
    end

    private

    def coin
      return '' unless @portrait

      %(<span class="coin"><img src="#{@portrait}" alt="the human"></span>)
    end

    def square
      return '' unless @square

      %(<span class="square"><img src="#{@square}" alt="the human"></span>)
    end
  end
end
