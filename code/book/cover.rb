module Book
  class Cover
    def initialize(name)
      @name = name
    end

    def front
      <<~HTML
        <section class="page cover" id="cover">
        <svg width="0" height="0" style="position:absolute" aria-hidden="true"><defs><g id="orn"><path d="M3 37 V14 Q3 3 14 3 H37" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/><path d="M11 12 Q17 4 24 9 Q20 15 14 13" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round"/><path d="M3 -1 L6.5 3 L3 7 L-.5 3Z" fill="currentColor"/></g></defs></svg>
        <span class="band b1" aria-hidden="true"></span>
        <span class="band b2" aria-hidden="true"></span>
        <span class="band b3" aria-hidden="true"></span>
        <span class="band b4" aria-hidden="true"></span>
        <svg class="orn o1" viewBox="0 0 40 40" aria-hidden="true"><use href="#orn"/></svg>
        <svg class="orn o2" viewBox="0 0 40 40" aria-hidden="true"><use href="#orn"/></svg>
        <svg class="orn o3" viewBox="0 0 40 40" aria-hidden="true"><use href="#orn"/></svg>
        <svg class="orn o4" viewBox="0 0 40 40" aria-hidden="true"><use href="#orn"/></svg>
        <div class="text">
        <h1>#{@name.title}</h1>
        <div class="emboss"><div class="art" role="img" aria-label="The Dude in gold"></div></div>
        <p>#{@name.subtitle}</p>
        </div></section>
      HTML
    end

    def back
      <<~HTML
        <section class="page back" id="back"><div class="text">
        <p>🎳</p>
        <p>The book is alive and grows.</p>
        </div></section>
      HTML
    end
  end
end
