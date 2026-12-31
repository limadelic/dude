require_relative 'section'

module Dude
  module Local
    module Key
      class Place
        def self.insert(lines, copied)
          sections = copied.group_by { |_, path, _| path }
          sections.reduce(lines) do |text, (path, rows)|
            placed(text, path, rows.flat_map { |_, _, group| group })
          end
        end

        def self.body(lines, path)
          at, rest = walk(lines, path)
          at && rest.empty? ? own(lines, at) : (0...0)
        end

        def self.placed(lines, path, added)
          at, rest = walk(lines, path)
          return appended(lines, rest, added) unless at

          inside(lines, at, [*rest.flat_map { |head| ["\n", head] }, *added])
        end

        def self.walk(lines, path, at = nil)
          return [at, []] if path.empty?

          child = child_of(lines, at, path.first)
          child ? walk(lines, path.drop(1), child) : [at, path]
        end

        def self.child_of(lines, at, head)
          found = matches(lines, at, head)
          level = level_of(head)
          found.find { |index| level_of(lines[index]) == level } || found.first
        end

        def self.matches(lines, at, head)
          scope = at ? within(lines, at) : (0...lines.size)
          title = title_of(head)
          Section.headings(lines).select do |index|
            scope.cover?(index) && title_of(lines[index]) == title
          end
        end

        def self.within(lines, at)
          level = level_of(lines[at])
          stop = Section.headings(lines).find do |index|
            index > at && level_of(lines[index]) <= level
          end
          (at + 1)...(stop || lines.size)
        end

        def self.own(lines, at)
          stop = Section.headings(lines).find { |index| index > at }
          (at + 1)...(stop || lines.size)
        end

        def self.inside(lines, at, added)
          body = own(lines, at)
          last = body.reject { |index| lines[index].strip.empty? }.last
          stop = (last || at) + 1
          [*lines[0...stop], *added, *lines[stop..]]
        end

        def self.appended(lines, path, added)
          gap = lines.empty? ? [] : ["\n"]
          heads = path.flat_map { |head| ["\n", head] }.drop(1)
          [*lines, *gap, *heads, *added]
        end

        def self.title_of(heading) = heading.sub(/\A#+/, '').strip

        def self.level_of(line) = line[/\A#+/].size
      end
    end
  end
end
