require_relative 'key/section'
require_relative 'text'

module Dude
  module Local
    class Tidy
      Section = Key::Section

      LINES = 40
      BYTES = 6144
      HEADING = 'New'
      MERGE = 'Merge its New section into Todo and Rules, ' \
              'remove the New section and its heading, then tidy'
      ORDER = 'the whole local with dude edit KEY WORDS, ' \
              'dude edit KEY off cuts a line: one short line per key, ' \
              'cut what is done or old, ' \
              'move the details of a dude to its local, ' \
              '40 lines and 6 KB at most. Never cut or reword the riley line.'

      def initialize(input, text = Text)
        @compact = input['source'] == 'compact'
        @text = text
      end

      def line(path)
        body = @text.read(path)
        return if body.empty?

        size = numbers(body) if over?(body)
        [size, order(body)].compact.join(' ') if size || @compact
      end

      private

      def over?(body) = body.lines.size > LINES || body.bytesize > BYTES

      def numbers(body)
        "It is #{body.lines.size} lines and " \
          "#{(body.bytesize / 1024.0).ceil(1)} KB."
      end

      def order(body) = "#{fresh?(body.lines) ? MERGE : 'Tidy'} #{ORDER}"

      def fresh?(lines)
        lines[Section.new(lines, HEADING, '##').body]
          .any? { |line| !line.strip.empty? }
      end
    end
  end
end
