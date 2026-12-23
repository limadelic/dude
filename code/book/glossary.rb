require 'erb'
require_relative 'links'
require_relative 'pages'
require_relative 'sheets'
require_relative 'term'
require_relative 'unit'

module Book
  class Glossary
    ROWS = 24
    def initialize(file, links)
      @file = file
      @links = links
    end

    def terms
      all.sort_by { |term| term.name.downcase }
    end

    def unit
      Unit.new(
        kind: 'glossary', id: 'glossary', name: 'Glossary', left: false,
        pages: pages
      )
    end

    private

    def pages
      Sheets.new(budget: ROWS, blocks: blocks).pages
        .each_with_index.map { |items, index| page(items, index) }
    end

    def page(items, index)
      head = index.zero? ? '<h1>Glossary</h1>' : ''
      "#{head}<dl>#{items}</dl>"
    end

    def blocks
      terms.map { |term| [2 + (term.text.length / 50.0).ceil, entry(term)] }
    end

    def all
      raw.scan(/^### (.+)\n(.+)$/).map { |name, text| Term.new(name, text) }
    end

    def raw
      File.read(@file, encoding: 'UTF-8')
    end

    def entry(term)
      text = Pages.html(@links.apply(term.text, @file)).strip
      %(<dt id="#{term.id}">#{ERB::Util.html_escape(term.name)}</dt>) +
        %(<dd>#{text}</dd>)
    end
  end
end
