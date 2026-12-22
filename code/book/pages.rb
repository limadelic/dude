require 'kramdown'

module Book
  class Pages
    def self.from(text)
      text.split(/^---$/).map { |page| html(page) }
    end

    def self.html(page)
      Kramdown::Document.new(page.strip, auto_ids: false).to_html
    end
  end
end
