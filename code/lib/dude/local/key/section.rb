module Dude
  module Local
    module Key
      class Section
        FENCE = /\A {0,3}(`{3,}|~{3,})/

        def self.heading?(line, depth = '#+')
          line.match?(/\A#{depth} /) || line.chomp == '#'
        end

        def self.headings(lines, depth = '#+')
          blocks = fenced(lines)
          lines.each_index.select do |at|
            plain = blocks.none? { |block| block.cover?(at) }
            plain && heading?(lines[at].scrub, depth)
          end
        end

        def self.fenced(lines)
          lines.each_index.with_object([]) do |at, blocks|
            next if blocks.any? { |block| block.cover?(at) }

            close = fence_close(lines, at)
            blocks << (at..close) if close
          end
        end

        def self.fence_close(lines, at)
          fence = opener(lines[at])
          return unless fence

          (at + 1...lines.size).find { |later| closes?(lines[later], fence) }
        end

        def self.opener(line)
          fence = line[FENCE, 1]
          rest = line.sub(FENCE, '')
          fence if fence && !(fence.start_with?('`') && rest.include?('`'))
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
          first = start
          following = Section.headings(@lines, @depth).find { |at| at > first }
          following || @lines.length
        end

        def body
          start ? (start + 1)...stop : (0...0)
        end
      end
    end
  end
end
