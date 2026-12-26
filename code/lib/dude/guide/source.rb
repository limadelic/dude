require_relative 'download'
require_relative 'parts'
require_relative 'saved'

module Dude
  module Guide
    class Source
      FRESH = 10 * 60

      def initialize(judge, path = nil)
        @judge = judge
        @saved = Saved.new(path)
      end

      def call
        copy = @saved.read
        old = copy && parts(copy.text)
        return old.merge(saved: false) if old && fresh?(copy)

        fetch(copy, old)
      end

      private

      def fetch(copy, old)
        page = Download.new(old && copy.etag).call
        return take(page, old) if page.is_a?(Download::Page)
        return keep(copy, old) if page == :not_changed

        old&.merge(saved: true)
      end

      def take(page, old)
        new_parts = parts(page.text)
        return old&.merge(saved: true) unless new_parts

        @saved.write(page)
        new_parts.merge(saved: false)
      end

      def keep(copy, old)
        return unless old

        @saved.write(Download::Page.new(copy.text, copy.etag))
        old.merge(saved: false)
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
