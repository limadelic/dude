require 'erb'
require_relative 'line'
require_relative 'unit'

module Book
  class Index
    NAME = 'Index'.freeze

    def initialize(units, terms, numbers)
      @units = units
      @terms = terms
      @numbers = numbers
    end

    def unit
      Unit.new(
        kind: 'index', id: 'index', name: NAME, left: false, pages: [html]
      )
    end

    def sections
      groups = entries.group_by { |entry| entry[:name][0].upcase }
      groups.map { |letter, list| section(letter, list) }.join
    end

    private

    def html
      "<h1>#{NAME}</h1>#{sections}"
    end

    def section(letter, list)
      lines = list.map { |entry| Line.new(**entry).to_s }.join
      "<h2>#{ERB::Util.html_escape(letter)}</h2><ul>#{lines}</ul>"
    end

    def entries
      listed = @units.select { |unit| unit.kind == 'pattern' }
      found = listed.map { |unit| pattern_entry(unit) }
      found += @terms.map { |term| term_entry(term) }
      found.sort_by { |entry| entry[:name].downcase }
    end

    def pattern_entry(unit)
      {
        kind: 'pattern', id: unit.id, name: unit.name,
        number: @numbers[unit.id]
      }
    end

    def term_entry(term)
      {
        kind: 'term', id: term.id, name: term.name,
        number: @numbers['glossary']
      }
    end
  end
end
