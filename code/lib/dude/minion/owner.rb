module Dude
  class Minion
    class Owner
      LINE = /^- (@[\w.]+):/
      FIRST = /\Aowner:\s*@?(.+?)\s*$/

      def initialize(input, name, text)
        @input = input
        @name = name
        @text = text
      end

      def reason
        return unless owners.any?
        return asks unless owner
        return if owner == @name

        "that is the job of @#{owner}, send it there"
      end

      private

      def asks = "open the prompt with owner: NAME, one of #{owners.join(', ')}"

      def owners
        @owners ||= @text.to_s.scan(LINE).flatten
      end

      def owner
        @input['prompt'].to_s[FIRST, 1]
      end
    end
  end
end
