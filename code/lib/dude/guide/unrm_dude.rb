require_relative '../dudes/aside'
require_relative '../refusal'
require_relative 'failed'
require_relative 'named'
require_relative 'start_mode'
require_relative 'typed'

module Dude
  module Guide
    class UnrmDude
      include Named

      BACK = 'This brings %s back and starts it'
      AS = 'This brings %s back as %s and starts it'
      NONE = 'failed: no dude named %s'

      def initialize(words)
        @words = words
      end

      def question
        asked { text }
      end

      private

      def verb = '-rm'

      def text
        refuse(Typed.refusal(@words)) unless name
        raise Failed, "#{NONE % name}\n" unless removed?

        sentence
      rescue Refusal => e
        raise Failed, "#{e.message}\n"
      end

      def sentence
        free = new_name
        head = free ? format(AS, name, free) : format(BACK, name)
        head + start.tail
      end

      def new_name = Dudes::Aside.plan(registry, @words).to_h[name]

      def removed? = registry.removed.include?(name)

      def start
        row = registry.removed_rows[name]
        StartMode.new(name, row['id'], row['dom'], registry)
      end
    end
  end
end
