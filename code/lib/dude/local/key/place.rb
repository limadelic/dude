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

        def self.section(lines, heading) = Section.new(lines, title_of(heading))

        def self.placed(lines, path, added)
          own = section(lines, path.last)
          return inside(lines, own, added) if own.start

          under(lines, path, added) || appended(lines, path, added)
        end

        def self.under(lines, path, added)
          return unless path.size > 1

          parent = section(lines, path[-2])
          inside(lines, parent, ["\n", path.last, *added]) if parent.start
        end

        def self.inside(lines, section, added)
          last = section.body.reject { |at| lines[at].strip.empty? }.last
          stop = (last || section.start) + 1
          [*lines[0...stop], *added, *lines[stop..]]
        end

        def self.appended(lines, path, added)
          missing = path.reject { |head| section(lines, head).start }
          gap = lines.empty? ? [] : ["\n"]
          heads = missing.flat_map { |head| ["\n", head] }.drop(1)
          [*lines, *gap, *heads, *added]
        end

        def self.title_of(heading) = heading.sub(/\A#+/, '').strip
      end
    end
  end
end
