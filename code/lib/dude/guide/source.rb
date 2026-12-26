require_relative 'download'
require_relative 'parts'
require_relative 'saved'

module Dude
  module Guide
    class Source
      FRESH = 10 * 60
      NET_FIRST = 'No net, man. The first time, the Guide needs it once.'
      NET_COPY = 'No net, man. This is the last copy you got.'
      BAD_FIRST = 'The Guide came in all wrong, man. Try again later.'
      BAD_COPY = 'The new Guide came in all wrong, man. ' \
        'This is the last copy you got.'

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
        Parts.new(text, @judge).call
      rescue StandardError
        nil
      end
    end
  end
end
