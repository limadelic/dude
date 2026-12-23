require 'kramdown'

module Book
  class Pages
    BREAK = "\u0001".freeze

    def self.from(text)
      mark(text).split(BREAK).map { |page| html(page) }
    end

    def self.mark(text)
      fenced = false
      text.each_line.map do |line|
        fenced ^= line.start_with?('```', '~~~')
        !fenced && line.chomp == '---' ? BREAK : line
      end.join
    end

    def self.html(page)
      text = page.strip.gsub(/^```/, '~~~')
      Kramdown::Document.new(text, auto_ids: false).to_html
    end
  end
end
