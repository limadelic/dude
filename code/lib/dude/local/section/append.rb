require_relative '../key/section'
require_relative '../key/place'
require_relative '../../terminal'

module Dude
  module Local
    module Section
      class Append
        Section = Local::Key::Section
        Place = Local::Key::Place
        ELI = '~/.claude/.eli.yml'

        def initialize(lines, regions)
          @lines = newline(lines)
          @regions = regions
        end

        def call(query, row)
          at = locate(query)
          return Place.inside(@lines, at, [row]) if at

          region(query, row) || partial(query, row)
        end

        private

        def newline(lines)
          return lines if lines.empty? || lines.last.end_with?("\n")

          [*lines[0...-1], "#{lines.last}\n"]
        end

        def heads = Section.headings(@lines)

        def title(at) = Place.title_of(@lines[at])

        def level(at) = Place.level_of(@lines[at])

        def locate(name) = heads.find { |at| title(at).casecmp?(name) }

        def partly?(at, query) = title(at).downcase.include?(query.downcase)

        def partial(query, row)
          found = heads.select { |at| partly?(at, query) }
          return Place.inside(@lines, found.first, [row]) if found.one?

          fail_with(query, found)
        end

        def fail_with(query, found)
          return Terminal.abort(more(query, found)) if found.any?

          Terminal.abort "no section named #{query}, name it first in #{ELI}"
        end

        def more(query, found)
          titles = found.map { |at| title(at) }.join(', ')
          "more than one section named #{query}: #{titles}"
        end

        def region(query, row)
          names = @regions.list
          index = names.index { |name| name.casecmp?(query) }
          made(names, index, row) if index
        end

        def made(names, index, row)
          depth, at = place(names, index)
          before, after = @lines.take(at), @lines.drop(at)
          block = ["#{'#' * depth} #{names[index]}\n", "\n", row]
          [*before, *gap(before.last), *block, *gap(after.first), *after]
        end

        def place(names, index)
          above = first_in(names.take(index).reverse)
          return [level(above), Place.within(@lines, above).end] if above

          below = first_in(names.drop(index + 1))
          return [level(below), below] if below

          [1, @lines.size]
        end

        def first_in(names) = names.filter_map { |name| locate(name) }.first

        def gap(line) = line.to_s.strip.empty? ? [] : ["\n"]
      end
    end
  end
end
