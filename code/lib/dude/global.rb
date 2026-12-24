require_relative 'local/section'
require_relative 'local/session'
require_relative 'local/text'

module Dude
  class Global
    FILE = 'CLAUDE.md'
    FENCE = /\A\s*(```|~~~)/
    Heading = Struct.new(:at, :level, :title)

    def run(words)
      path = File.join(Local::Session.home, FILE)
      abort 'no global CLAUDE.md' unless File.file?(path)

      lines = Local::Text.read(path).lines
      return print(lines.join) if words.empty?

      puts section(lines, words.join(' '))
    end

    private

    def section(lines, query)
      heads = headings(lines)
      found = pick(heads, query.downcase)
      fail_with(query, found) unless found.size == 1
      body(lines, found.first, heads)
    end

    def fail_with(query, found)
      return abort("no section named #{query}") if found.empty?

      titles = found.map(&:title).join(', ')
      abort "more than one section named #{query}: #{titles}"
    end

    def pick(heads, wanted)
      exact = heads.find { |head| head.title.downcase == wanted }
      return [exact] if exact

      heads.select { |head| head.title.downcase.include?(wanted) }
    end

    def headings(lines)
      fenced = false
      lines.each_with_index.filter_map do |line, at|
        fenced = !fenced if FENCE.match?(line)
        heading(line, at) unless fenced || FENCE.match?(line)
      end
    end

    def heading(line, at)
      return unless Local::Section.heading?(line)

      Heading.new(at, line[/\A#+/].size, line.sub(/\A#+/, '').strip)
    end

    def body(lines, head, heads)
      after = heads.find { |o| o.at > head.at && o.level <= head.level }
      part = lines[head.at...(after ? after.at : lines.size)]
      part.reverse.drop_while { |line| line.strip.empty? }.reverse.join
    end
  end
end
