require_relative '../../../terminal'
require_relative '../../../local/key/section'
require_relative '../../../local/items'
require_relative '../../../files'

module Dude
  module Interface
    module Commands
      module Notes
        class Document
          Section = Local::Key::Section
          Items = Local::Items
          FENCE = /\A\s*(`{3,}|~{3,})/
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

          def found?(words)
            @source.present? &&
              pick(headings(read), words.join(' ').downcase).size == 1
          end

          private

          def read
            @source.text.lines
          rescue SystemCallError
            Terminal.abort @unreadable
          end

          def section(lines, query)
            heads = headings(lines)
            found = pick(heads, query.downcase)
            fail_with(query, found) unless found.size == 1
            body(lines, found.first, heads)
          end

          def fail_with(query, found)
            return Terminal.abort("no section named #{query}") if found.empty?

            titles = found.map(&:title).join(', ')
            Terminal.abort "more than one section named #{query}: #{titles}"
          end

          def pick(heads, wanted)
            exact = heads.find { |head| head.title.downcase == wanted }
            return [exact] if exact

            heads.select { |head| head.title.downcase.include?(wanted) }
          end

          def headings(lines)
            fence = nil
            lines.each_with_index.filter_map do |line, at|
              open, fence = fence, next_fence(line, fence)
              heading(line, at) unless open || fence
            end
          end

          def next_fence(line, fence)
            return line[FENCE, 1] unless fence

            closes?(line, fence) ? nil : fence
          end

          def closes?(line, fence)
            line.strip.match?(/\A#{fence[0]}{#{fence.size},}\z/)
          end

          def heading(raw, at)
            line = raw.dup.force_encoding('UTF-8').scrub
            return unless Section.heading?(line)

            Heading.new(at, line[/\A#+/].size, line.sub(/\A#+/, '').strip)
          end

          def body(lines, head, heads)
            after = heads.find { |o| o.at > head.at && o.level <= head.level }
            part = lines[head.at...(after ? after.at : lines.size)]
            show(part).join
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
