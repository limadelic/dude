module Dude
  module Transcript
    def self.all(...) = ModelFamilies.all(...)

    module ModelFamilies
      def self.all = ALL

      ALL = [
        ['haiku', '🐸'], ['opus', '🎭'], ['sonnet', '🎸'],
        ['fable', '🦄']
      ]
    end
  end
end
