module Book
  class Cover
    def front
      <<~HTML
        <section class="page cover" id="cover"><div class="text">
        <h1>Patterns</h1>
        <p>that evolve agents</p>
        <p>🎳</p>
        <p>a living book</p>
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
