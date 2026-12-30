module Dude
  module Local
    module Key
      class Section
        FENCE = /\A\s*(`{3,}|~{3,})/

        def self.heading?(line, depth = '#+')
          line.match?(/\A#{depth} /) || line.chomp == '#'
        end

        def self.headings(lines, depth = '#+')
          fence = nil
          lines.each_index.select do |at|
            open, fence = fence, next_fence(lines[at], fence)
            !open && !fence && heading?(lines[at].scrub, depth)
          end
        end

        def self.next_fence(line, fence)
          return line[FENCE, 1] unless fence

          closes?(line, fence) ? nil : fence
        end

        def self.closes?(line, fence)
          line.strip.match?(/\A#{fence[0]}{#{fence.size},}\z/)
        end

        def initialize(lines, name, level = '#+', depth = '#+')
          @lines = lines
          @name = name
          @level = level
          @depth = depth
        end

        def start
          pattern = /\A#{@level} #{Regexp.escape(@name)}\z/
          heads = Section.headings(@lines)
          heads.find { |at| @lines[at].rstrip.match?(pattern) }
        end

        def stop
          following = Section.headings(@lines, @depth).find { |at| at > start }
          following || @lines.length
        end

        def body
          start ? (start + 1)...stop : (0...0)
        end
      end
    end
  end
end
