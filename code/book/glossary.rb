require_relative 'term'
require_relative 'unit'

module Book
  class Glossary
    def initialize(file)
      @file = file
    end

    def terms
      all.sort_by { |term| term.name.downcase }
    end

    def unit
      Unit.new(
        kind: 'glossary', id: 'glossary', name: 'Glossary', left: false,
        pages: [html]
      )
    end

    private

    def all
      raw.scan(/^### (.+)\n(.+)$/).map { |name, text| Term.new(name, text) }
    end

    def raw
      File.read(@file, encoding: 'UTF-8')
    end

    def html
      "<h1>Glossary</h1><dl>#{terms.map { |term| entry(term) }.join}</dl>"
    end

    def entry(term)
      %(<dt id="#{term.id}">#{term.name}</dt><dd>#{term.text}</dd>)
    end
  end
end
