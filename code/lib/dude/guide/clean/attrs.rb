module Dude
  module Guide
    class Clean
      class Attrs
        CLASSES = %w[
          pattern page text name number front left right dude term session
          blank chapter you part glossary says band opening contents endpaper
          index rule art b1 b2 b3 b4 back by byline coin cover emboss r1 r2
          title
        ]
        ID = /\A[a-z][a-z0-9_]*\z/
        DATA = /\A[A-Za-z0-9_-]+\z/
        HREF = /\A#[a-z][a-z0-9_]*\z/
        SRC = %r{\Ahttps://xvcd\.org/[A-Za-z0-9_/.-]+\z}
        RULES = {
          'class' => :classes, 'id' => :id, 'data-id' => :data_id,
          'aria-label' => :label,
          'aria-hidden' => :hidden, 'role' => :role, 'href' => :link,
          'src' => :source, 'alt' => :alt
        }

        def initialize(name, pairs, ids, taken)
          @name = name
          @pairs = pairs.uniq(&:first).to_h
          @ids = ids
          @taken = taken
        end

        def drop? = @name == 'img' && !source('src')

        def to_s
          list.map { |key, value| %( #{key}="#{value}") }.join
        end

        private

        def list
          return [] if @name == 'ol'

          @pairs.keys.map { |key| [key, check(key)] }.select(&:last)
        end

        def check(key)
          return unless RULES.key?(key)

          send(RULES[key], key)
        end

        def classes(key)
          names = text(key).split.select { |name| CLASSES.include?(name) }
          names.join(' ') unless names.empty?
        end

        def id(key)
          value = text(key)
          value if value.match?(ID) && @ids.add?(value)
        end

        def data_id(key)
          return unless @name == 'li'

          pick(key, DATA)
        end

        def label(key) = Text.plain(@pairs[key])

        def hidden(key) = fixed(key, 'true')

        def role(key) = fixed(key, 'img')

        def fixed(key, word)
          word if text(key) == word
        end

        def link(key)
          return unless @name == 'a'

          value = pick(key, HREF)
          value unless value && @taken.include?(value.delete_prefix('#'))
        end

        def source(key) = @name == 'img' && pick(key, SRC)

        def alt(key) = @name == 'img' && Text.plain(@pairs[key])

        def pick(key, pattern)
          value = text(key)
          value if value.match?(pattern) && !value.include?('..')
        end

        def text(key) = Text.value(@pairs.fetch(key, ''))
      end
    end
  end
end
