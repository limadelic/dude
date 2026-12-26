require 'cgi'
require 'json'
require_relative 'sheet/missing'

module Dude
  module Guide
    class Sheet
      PLACES = {
        live: ['<meta name="dude-live" content="', '"'],
        line: ['<meta name="dude-line" content="', '"'],
        title: ['<title>', '</title>'],
        book: ['<main id="book">', '</main>'],
        art: ['<pre class="banner" aria-hidden="true">', '</pre>'],
        user: ['<p class="user">', '</p>'],
        name: ['<p class="name">', '</p>'],
        edition: ['<dd data-fact="edition">', '</dd>'],
        shell: ['<dd data-fact="shell">', '</dd>'],
        search: [
          '<script type="application/json" id="search_index">', '</script>'
        ]
      }

      def initialize(frame, parts)
        @frame = frame
        @parts = parts || {}
      end

      def html
        out = @frame.dup
        spans.sort.reverse_each { |from, to, text| out[from...to] = text }
        out
      end

      private

      def spans
        PLACES.map do |key, (open, close)|
          span(open, close, texts.fetch(key, ''))
        end
      end

      def span(open, close, text)
        from = locate(open)
        [from + open.size, locate(close, from + open.size), text]
      end

      def locate(mark, from = 0)
        at = @frame&.index(mark, from)
        raise Missing, "the frame lacks #{mark}" unless at

        at
      end

      def texts
        @texts ||= {
          live: @parts[:saved] ? 'saved' : '',
          line: CGI.escapeHTML(@parts[:line].to_s),
          title: CGI.escapeHTML(@parts.fetch(:title, '')),
          book: @parts.fetch(:book, ''),
          search: search
        }.merge(banner)
      end

      def banner
        words = @parts.fetch(:banner, {})
        words.transform_values { |word| CGI.escapeHTML(word) }
      end

      def search
        JSON.generate(@parts.fetch(:search, [])).gsub('<') { '\u003c' }
      end
    end
  end
end
