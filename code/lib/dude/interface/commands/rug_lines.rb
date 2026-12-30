require_relative '../../local/items'
require_relative '../../local/item_edit'
require_relative '../../local/key/section'
require_relative '../../files'
require_relative '../../env'
require_relative '../../terminal'

module Dude
  module Interface
    module Commands
      class RugLines
        Items = Local::Items
        ItemEdit = Local::ItemEdit
        Section = Local::Key::Section
        KEY = ItemEdit::KEY

        def initialize(document)
          @document = document
        end

        def run(words, numbers)
          head, part = @document.take(words)
          items = Items.new(part)
          gone = numbers.find { |number| missing?(items, number) }
          Terminal.abort "no item #{gone} in #{head.title}" if gone
          add(numbers.uniq.map { |number| pick(part, items, number) })
        end

        private

        def missing?(items, number)
          !number.positive? || items.positions[number - 1].nil?
        end

        def pick(part, items, number)
          groups = items.groups
          at = items.positions[number - 1]
          [number, chain(part, groups, at), groups[at]]
        end

        def chain(part, groups, at)
          start = groups.take(at).sum(&:size)
          heads = Section.headings(part).take_while { |index| index < start }
          heads.reverse.reduce([]) { |path, index| climb(path, part[index]) }
        end

        def climb(path, head)
          path.empty? || level(head) < level(path.first) ? [head, *path] : path
        end

        def level(head) = head[/\A#+/].size

        def add(picks)
          lines = local
          copied, stayed = split(picks, lines)
          write(copied, lines) if copied.any?
          report(copied.map(&:first), stayed.map(&:first))
        end

        def split(picks, lines)
          picks.partition { |_, _, group| !there?(group, lines) }
        end

        def write(copied, lines)
          Files.mkdir_p(File.dirname(target))
          Files.replace(target, insert(copied, lines).join)
        end

        def target = Files.real(path) || path

        def insert(copied, lines)
          sections = copied.group_by { |_, path, _| path }
          sections.reduce(lines) do |text, (path, rows)|
            placed(text, path, rows.flat_map { |_, _, group| group })
          end
        end

        def there?(group, lines)
          line = group.first
          key = line[KEY, 1]
          same = lines.any? { |row| row[KEY, 1] == key }
          lines.include?(line) || (key && same)
        end

        def local
          text = Files.found(path, encoding: 'UTF-8').to_s
          text.empty? || text.end_with?("\n") ? text.lines : "#{text}\n".lines
        end

        def placed(lines, path, added)
          own = Section.new(lines, title_of(path.last))
          return inside(lines, own, added) if own.start

          under(lines, path, added) || appended(lines, path.last, added)
        end

        def under(lines, path, added)
          return unless path.size > 1

          parent = Section.new(lines, title_of(path[-2]))
          inside(lines, parent, ["\n", path.last, *added]) if parent.start
        end

        def inside(lines, section, added)
          last = section.body.reject { |at| lines[at].strip.empty? }.last
          stop = (last || section.start) + 1
          [*lines[0...stop], *added, *lines[stop..]]
        end

        def appended(lines, heading, added)
          gap = lines.empty? ? [] : ["\n"]
          [*lines, *gap, heading, *added]
        end

        def title_of(heading) = heading.sub(/\A#+/, '').strip

        def report(copied, stayed)
          Terminal.puts "copied: #{copied.join(' ')}" if copied.any?
          Terminal.puts "there already: #{stayed.join(' ')}" if stayed.any?
        end

        def path = File.join(Env.claude, 'CLAUDE.md')
      end
    end
  end
end
