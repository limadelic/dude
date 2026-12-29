module Dude
  class Minion
    class Owner
      LINE = /^- (@[\w.]+):/
      FIRST = /\Aowner:\s*@?(.+?)\s*$/

      def initialize(input, name, definitions)
        @input = input
        @name = name
        @definitions = definitions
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
        @owners ||= text.scan(LINE).flatten
      end

      def text
        @definitions.text(@input['subagent_type']).to_s
      end

      def owner
        @input['prompt'].to_s[FIRST, 1]
      end
    end
  end
end
