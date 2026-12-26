require 'strscan'
require_relative '../clean'

module Dude
  module Guide
    class Parts
      class Scan
        Element = Struct.new(:attrs, :inner, :whole)

        def initialize(html)
          @html = html
        end

        def live
          s = StringScanner.new(@html)
          out = []
          out << (s.skip(/<!--/) ? comment(s) : piece(s)) until s.eos?
          out.join
        end

        def elements(text, name)
          s = StringScanner.new(text)
          found = []
          found << element(s, text, name) while s.scan_until(open_tag(name))
          found.compact
        end

        private

        def open_tag(name) = %r{<#{name}(?=[\s/>])}i

        def close_tag(name) = %r{</#{name}\s*>}i

        def comment(s)
          s.skip_until(/-->/) || s.terminate
          ''
        end

        def piece(s)
          return script(s) if s.check(/<script\b/i)

          s.scan(/[^<]+|</)
        end

        def script(s)
          open = s.scan(/<script\b[^<>]*>/i) or return s.getch
          body = s.scan_until(close_tag('script'))
          return unclosed(s, open) unless body

          open.include?('search_index') ? open + body : ''
        end

        def unclosed(s, open)
          s.terminate
          open.include?('search_index') ? open : ''
        end

        def element(s, text, name)
          start = s.pos - s.matched.bytesize
          attrs = Clean::Tag.attributes(s) or return
          inner = body(s, text, name) or return
          Element.new(attrs.to_h, inner, text.byteslice(start, s.pos - start))
        end

        def body(s, text, name)
          from = s.pos
          return s.terminate && nil unless s.scan_until(close_tag(name))

          text.byteslice(from, s.pos - from - s.matched.bytesize)
        end
      end
    end
  end
end
