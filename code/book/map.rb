require 'erb'
require_relative 'unit'

module Book
  class Map
    NAME = 'Pattern map'.freeze

    def initialize(units)
      @units = units
      @by_id = units.to_h { |unit| [unit.id, unit] }
    end

    def unit
      Unit.new(
        kind: 'map', id: 'map', name: NAME, left: false, pages: [html]
      )
    end

    private

    def html
      list = parts.map { |part| part_item(part) }.join
      "<h1>#{NAME}</h1><ul class=\"map\">#{list}</ul>"
    end

    def parts
      @units.chunk_while { |_, unit| unit.kind != 'part' }.to_a
    end

    def part_item(group)
      head, *patterns = group
      inner = patterns.map { |pattern| pattern_item(pattern) }.join
      %(<li class="part">#{link(head)}<ul>#{inner}</ul></li>)
    end

    def pattern_item(pattern)
      %(<li class="pattern">#{link(pattern)}#{targets(pattern)}</li>)
    end

    def targets(pattern)
      ids = pattern.pages.join.scan(/href="#([^"]+)"/).flatten.uniq
      return '' if ids.empty?

      names = ids.map { |id| link(@by_id[id]) }.join(', ')
      %(<span class="to">#{names}</span>)
    end

    def link(unit)
      %(<a href="##{unit.id}">#{ERB::Util.html_escape(unit.name)}</a>)
    end
  end
end
