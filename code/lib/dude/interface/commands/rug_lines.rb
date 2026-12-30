require_relative '../../local/items'
require_relative '../../local/item_edit'
require_relative '../../local/key/section'
require_relative '../../files'
require_relative '../../env'
require_relative '../../terminal'
require_relative '../../local/key/place'

module Dude
  module Interface
    module Commands
      class RugLines
        Items = Local::Items
        ItemEdit = Local::ItemEdit
        Section = Local::Key::Section
        Place = Local::Key::Place
        KEY = ItemEdit::KEY

        def initialize(document, file: global_file, section: nil)
          @document = document
          @file = file
          @section = section
        end

        def run(words, numbers)
          head, part = take(words)
          items = Items.new(part)
          wanted = numbers.empty? ? (1..items.positions.size).to_a : numbers
          check(head, items, wanted)
          add(wanted.uniq.map { |number| pick(part, items, number) })
        end

        private

        def take(words)
          head, part = @document.take(words)
          [head, part.map { |line| line.end_with?("\n") ? line : "#{line}\n" }]
        end

        def check(head, items, numbers)
          gone = numbers.find { |number| missing?(items, number) }
          Terminal.abort "no item #{gone} in #{head.title}" if gone
        end

        def missing?(items, number)
          !number.positive? || items.positions[number - 1].nil?
        end

        def pick(part, items, number)
          groups = items.groups
          at = items.positions[number - 1]
          [number, chain(part, groups, at), groups[at]]
        end

        def chain(part, groups, at)
          return ["## #{@section}\n"] if @section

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
          picks.partition { |_, path, group| !there?(path, group, lines) }
        end

        def write(copied, lines)
          Files.mkdir_p(File.dirname(target))
          Files.replace(target, Place.insert(lines, copied).join)
        end

        def target = Files.real(@file) || @file

        def there?(path, group, lines)
          line = group.first
          key = line[KEY, 1]
          own = Place.section(lines, path.last)
          same = lines[own.body].any? { |row| row[KEY, 1] == key }
          lines.include?(line) || (key && same)
        end

        def local
          text = Files.found(@file, encoding: 'UTF-8').to_s
          text.empty? || text.end_with?("\n") ? text.lines : "#{text}\n".lines
        end

        def report(copied, stayed)
          Terminal.puts "copied: #{copied.join(' ')}" if copied.any?
          Terminal.puts "there already: #{stayed.join(' ')}" if stayed.any?
        end

        def global_file = File.join(Env.claude, 'CLAUDE.md')
      end
    end
  end
end
