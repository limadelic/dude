require 'erb'
require_relative 'sheets'
require_relative 'unit'

module Book
  class Map
    NAME = 'Pattern map'.freeze
    ROWS = 20

    def initialize(units)
      @units = units
      @by_id = units.to_h { |unit| [unit.id, unit] }
    end

    def unit
      Unit.new(
        kind: 'map', id: 'map', name: NAME, left: false, pages: pages
      )
    end

    private

    def pages
      Sheets.new(budget: ROWS, blocks: blocks).pages do |items, index|
        page(items, index)
      end
    end

    def page(items, index)
      head = index.zero? ? "<h1>#{NAME}</h1>" : ''
      %(#{head}<ul class="map">#{items}</ul>)
    end

    def blocks
      @units.map do |unit|
        item = unit.kind == 'part' ? part_item(unit) : pattern_item(unit)
        [(item.gsub(/<[^>]+>/, '').length / 50.0).ceil, item]
      end
    end

    def part_item(part)
      %(<li class="part">#{link(part)}</li>)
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
