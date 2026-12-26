require_relative 'download'
require_relative 'parts'
require_relative 'saved'

module Dude
  module Guide
    class Source
      FRAME = File.join(__dir__, 'page', 'frame.html')
      TAKEN = File.read(FRAME, encoding: 'UTF-8').scan(/\bid="([^"]+)"/).flatten
      FRESH = 10 * 60
      NET_FIRST = 'The first start gets the book from the internet. ' \
        'Connect, then run dude guide again.'
      NET_COPY = 'There is no internet connection, so this is your last ' \
        'saved copy of the book.'
      BAD_FIRST = 'The book did not arrive complete. ' \
        'Run dude guide again later.'
      BAD_COPY = 'The new book did not arrive complete, so this is your ' \
        'last saved copy.'

      def initialize(judge, path = nil)
        @judge = judge
        @saved = Saved.new(path)
      end

      def call
        copy = @saved.read
        old = copy && parts(copy.text)
        return old.merge(saved: false, line: nil) if old && fresh?(copy)

        fetch(copy, old)
      end

      private

      def fetch(copy, old)
        page = Download.new(old && copy.etag).call
        return take(page, old) if page.is_a?(Download::Page)
        return keep(copy, old) if page == :not_changed

        lost(page, old)
      end

      def take(page, old)
        new_parts = parts(page.text)
        return lost(:bad, old) unless new_parts

        @saved.write(page)
        new_parts.merge(saved: false, line: nil)
      end

      def keep(copy, old)
        return lost(:bad, old) unless old

        @saved.write(Download::Page.new(copy.text, copy.etag))
        old.merge(saved: false, line: nil)
      end

      def lost(cause, old)
        return { line: cause == :net ? NET_FIRST : BAD_FIRST } unless old

        old.merge(saved: true, line: cause == :net ? NET_COPY : BAD_COPY)
      end

      def fresh?(copy)
        age = Time.now.to_i - copy.at
        age >= 0 && age < FRESH
      end

      def parts(text)
        Parts.new(text, @judge, TAKEN).call
      rescue StandardError
        nil
      end
    end
  end
end
