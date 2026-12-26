require 'json'
require_relative 'clean'
require_relative 'commands'
require_relative 'parts/scan'

module Dude
  module Guide
    class Parts
      KEYS = %w[chapter id lines name number]

      def initialize(html, judge, taken = [])
        @judge = judge
        @taken = taken
        @scan = Scan.new(html)
        @live = html.valid_encoding? ? @scan.live : ''
        cut_index
      end

      def call
        parts = { title: title, book: book, banner: banner, search: search }
        parts unless parts.value?(nil)
      end

      private

      def elements(text, name) = @scan.elements(text, name)

      def with(list, key, value)
        list.select { |el| el.attrs.fetch(key, '').split.include?(value) }
      end

      def one(list) = list.size == 1 ? list.first : nil

      def cut_index
        @index = one(with(elements(@live, 'script'), 'id', 'search_index'))
        @live = @live.sub(@index.whole, '') if @index
      end

      def one_inner(html, name, id)
        one(with(elements(html, name), 'id', id))&.inner
      end

      def main
        one(with(elements(@live, 'main'), 'id', 'book'))
      end

      def outside
        main ? @live.sub(main.whole, '') : @live
      end

      def text_of(html, name, key, value)
        el = one(with(elements(html, name), key, value)) or return
        Clean::Text.value(el.inner)
      end

      def title
        el = one(elements(@live, 'title')) or return
        Clean::Text.value(el.inner)
      end

      def book
        html = main&.inner or return
        Commands.new(Clean.new(html, @taken).html, @judge).html
      rescue Clean::Limit
        nil
      end

      def banner
        motd = one_inner(outside, 'template', 'motd') or return
        parts = {
          art: text_of(motd, 'pre', 'class', 'banner'),
          user: text_of(motd, 'p', 'class', 'user'),
          name: text_of(motd, 'p', 'class', 'name'),
          edition: text_of(motd, 'dd', 'data-fact', 'edition'),
          shell: text_of(motd, 'dd', 'data-fact', 'shell')
        }
        parts unless parts.value?(nil)
      end

      def search
        body = @index&.inner or return
        list(JSON.parse(body))
      rescue JSON::ParserError
        nil
      end

      def list(data)
        return unless data.is_a?(Array)

        entries = data.map { |value| record(value) }
        entries unless entries.include?(nil)
      end

      def record(value)
        return unless value.is_a?(Hash) && value.keys.sort == KEYS
        return unless valid?(value)

        value.merge('lines' => value['lines'].map(&:dup))
      end

      def valid?(value)
        texts = value.values_at('id', 'chapter', 'name').all?(String)
        lines = value['lines'].is_a?(Array) && value['lines'].all?(String)
        texts && lines && value['number'].is_a?(Integer)
      end
    end
  end
end
