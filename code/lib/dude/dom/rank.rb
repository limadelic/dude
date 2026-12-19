module Dude
  module Dom
    module Rank
      def self.of(name, don, created_at: nil)
        return [2, created_at] unless name

        [(don && name.start_with?(don)) ? 0 : 1, name.downcase]
      end
    end
  end
end
