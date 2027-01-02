require_relative '../../../local/section/items'
require_relative '../../../local/section/item_edit'
require_relative '../../../local/key/section'
require_relative '../../../local/recap/lock'
require_relative '../../../files'
require_relative '../../../env'
require_relative '../../../terminal'
require_relative '../../../local/key/place'
require_relative '../../../local/text'

module Dude
  module Interface
    module Commands
      class Rug
        class Lines
          LocalSection = Local::Section
          Items = LocalSection::Items
          ItemEdit = LocalSection::ItemEdit
          Section = Local::Key::Section
          Place = Local::Key::Place
          Text = Local::Text
          Recap = Local::Recap
          Lock = Recap::Lock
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
            [head, part.map { |line| newline(line) }]
          end

          def newline(line) = line.end_with?("\n") ? line : "#{line}\n"

          def check(head, items, numbers)
            Terminal.abort "no items in #{head.title}" if numbers.empty?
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
            higher = path.empty? || level(head) < level(path.first)
            higher ? [head, *path] : path
          end

          def level(head) = head[/\A#+/].size

          def add(picks)
            copied, stayed = Lock.new(Lock.key(target)).call { edit(picks) }
            report(copied.map(&:first), stayed.map(&:first))
          end

          def edit(picks)
            lines = local
            copied, stayed = split(picks, lines)
            write(copied, lines) if copied.any?
            [copied, stayed]
          end

          def split(picks, lines)
            picks.partition { |_, path, group| !there?(path, group, lines) }
          end

          def write(copied, lines)
            Files.mkdir_p(File.dirname(target))
            Files.replace(target, Text.trim(Place.insert(lines, copied).join))
          end

          def target = Files.real(@file) || @file

          def there?(path, group, lines)
            line = group.first
            rows = lines[Place.body(lines, path)]
            seen = @section ? rows : lines
            seen.include?(line) || same_key?(rows, line)
          end

          def same_key?(rows, line)
            key = line[KEY, 1]
            key && rows.any? { |row| row[KEY, 1] == key }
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
end
