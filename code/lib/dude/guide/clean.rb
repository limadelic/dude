require 'set'
require 'strscan'
require_relative 'clean/attrs'
require_relative 'clean/limit'
require_relative 'clean/tag'
require_relative 'clean/text'

module Dude
  module Guide
    class Clean
      BYTES = 2 * 1024 * 1024
      DEPTH = 32
      TAGS = %w[
        p span code li section div footer pre ul dd dt dl h1 h2
        strong a img
      ]
      VOID = %w[img]
      CONTROL = /[\x00-\x08\x0b-\x1f\x7f]/
      JUNK = /<!--.*?(?:-->|\z)|<[!?][^>]*>?/m
      CLOSING = %r{</([a-zA-Z][a-zA-Z0-9]*)[^<>]*>}
      RAW = %r{<(script|style|iframe|svg|math|template|noscript|textarea|
        title|object|embed|xmp|plaintext)(?=[\s/>])}ix

      def initialize(text, taken = [])
        raise Limit, 'over 2 MB' if text.bytesize > BYTES

        @in = StringScanner.new(clean(text))
        @taken = Set.new(taken)
        @ids = @taken.dup
        @out, @stack = [], []
      end

      def html
        walk
        @stack.reverse_each { |name| @out << "</#{name}>" }
        @out.join
      end

      private

      def clean(text)
        text.dup.force_encoding(Encoding::UTF_8).scrub('').gsub(CONTROL, '')
      end

      def walk
        until @in.eos?
          @in.check(/</) ? markup : words
        end
      end

      def words
        @out << Text.plain(@in.scan(/[^<]+/))
      end

      def markup
        return if @in.skip(JUNK)
        return drop_raw if @in.check(RAW)
        return close_tag if @in.check(CLOSING)

        open_tag
      end

      def drop_raw
        @in.scan(RAW)
        @in.scan_until(%r{</#{@in[1].downcase}(?=[\s/>])[^>]*>?}i) ||
          @in.terminate
      end

      def close_tag
        @in.scan(CLOSING)
        close(@in[1].downcase)
      end

      def close(name)
        index = @stack.rindex(name) or return
        @out << "</#{@stack.pop}>" while @stack.size > index
      end

      def open_tag
        start = @in.pos
        tag = Tag.parse(@in)
        return element(tag) if tag

        @in.pos = start + 1
        @out << '&lt;'
      end

      def element(tag)
        return unless TAGS.include?(tag.name)

        attrs = Attrs.new(tag.name, tag.pairs, @ids, @taken)
        return if attrs.drop?

        @out << "<#{tag.name}#{attrs}>"
        push(tag.name) unless VOID.include?(tag.name)
      end

      def push(name)
        raise Limit, 'nesting over 32' if @stack.size >= DEPTH

        @stack << name
      end
    end
  end
end
