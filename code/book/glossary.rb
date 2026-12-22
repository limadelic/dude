require 'erb'
require_relative 'links'
require_relative 'pages'
require_relative 'term'
require_relative 'unit'

module Book
  class Glossary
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
      text = Pages.html(@links.apply(term.text, @file)).strip
      %(<dt id="#{term.id}">#{ERB::Util.html_escape(term.name)}</dt>) +
        %(<dd>#{text}</dd>)
    end
  end
end
