require_relative '../../../terminal'
require_relative '../../../local/key/section'
require_relative '../../../local/section/items'
require_relative '../../../files'

module Dude
  module Interface
    module Commands
      module Notes
        class Document
          Section = Local::Key::Section
          LocalSection = Local::Section
          Items = LocalSection::Items
          Heading = Struct.new(:at, :level, :title)

          def initialize(source, missing, unreadable, numbered: false)
            @source = source
            @missing = missing
            @unreadable = unreadable
            @numbered = numbered
          end

          def run(words)
            Terminal.abort @missing unless @source.present?

            lines = read
            return Terminal.print(lines.join) if words.empty?

            Terminal.puts section(lines, words.join(' '))
          end

          def take(words)
            Terminal.abort @missing unless @source.present?

            lines = read
            heads = headings(lines)
            head = one(heads, words.join(' '))
            [head, body(lines, head, heads)]
          end

          def cut(words, numbers)
            Terminal.abort @missing unless @source.present?

            lines, head, span = locate(words)
            part = kept(lines[span], numbers, head)
            [*lines[0...span.begin], *part, *lines[span.end..]].join
          end

          def found?(words, whole: false)
            @source.present? &&
              pick(headings(read), words.join(' ').downcase, whole:).size == 1
          end

          private

          def read
            @source.text.lines
          rescue SystemCallError
            Terminal.abort @unreadable
          end

          def section(lines, query)
            heads = headings(lines)
            show(body(lines, one(heads, query), heads)).join
          end

          def one(heads, query)
            found = pick(heads, query.downcase)
            fail_with(query, found) unless found.size == 1
            found.first
          end

          def fail_with(query, found)
            return Terminal.abort("no section named #{query}") if found.empty?

            titles = found.map(&:title).join(', ')
            Terminal.abort "more than one section named #{query}: #{titles}"
          end

          def pick(heads, wanted, whole: false)
            exact = heads.find { |head| head.title.downcase == wanted }
            return [exact] if exact
            return [] if whole

            heads.select { |head| head.title.downcase.include?(wanted) }
          end

          def headings(lines)
            Section.headings(lines).map { |at| heading(lines[at], at) }
          end

          def heading(raw, at)
            line = raw.dup.force_encoding('UTF-8').scrub
            Heading.new(at, line[/\A#+/].size, line.sub(/\A#+/, '').strip)
          end

          def locate(words)
            lines = read
            heads = headings(lines)
            head = one(heads, words.join(' '))
            [lines, head, span(lines, head, heads)]
          end

          def kept(part, numbers, head)
            items = Items.new(part)
            gone = numbers.map { |number| position(items, number, head) }
            kept = items.groups.reject.with_index { |_, at| gone.include?(at) }
            kept.flatten(1)
          end

          def position(items, number, head)
            at = number.positive? && items.positions[number - 1]
            at || Terminal.abort("no item #{number} in #{head.title}")
          end

          def body(lines, head, heads) = lines[span(lines, head, heads)]

          def span(lines, head, heads)
            after = heads.find { |o| o.at > head.at && o.level <= head.level }
            head.at...(after ? after.at : lines.size)
          end

          def show(part)
            rows = part.reverse.drop_while { |line| line.strip.empty? }.reverse
            @numbered ? Items.new(rows).numbered : rows
          end
        end
      end
    end
  end
end
