require_relative 'clean'

module Dude
  module Guide
    class Commands
      BLOCK = %r{<pre[^>]*><code[^>]*>.*?</code></pre>}m
      SPAN = %r{<span class="front (?:dude|you)">(?:dude:~\$|you\$)}
      PROMPT = %r{#{SPAN}(?: </span>|</span> )}
      LINE = /(#{PROMPT})([^\n<]*)(?=\n|<\/code>)/
      ASCII = /\A[\x20-\x7e]+\z/
      PUT = '<span class="put" role="button" tabindex="0" ' \
        'data-put="%<text>s">%<text>s</span>'

      def initialize(html, judge)
        @html = html
        @judge = judge
      end

      def html
        @html.gsub(BLOCK) { |block| lines(block) }
      end

      private

      def lines(block)
        block.gsub(LINE) { mark(Regexp.last_match) }
      end

      def mark(match)
        prompt, raw = match.captures
        span = put(raw)
        span ? prompt + span : match[0]
      end

      def put(raw)
        text = Clean::Text.value(raw)
        return unless ASCII.match?(text) && @judge.allowed?(text)

        format(PUT, text: Clean::Text.plain(raw))
      end
    end
  end
end
