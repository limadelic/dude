module Dude
  module Dom
    module Rank
      def self.of(name, created_at, don)
        return [2, created_at] unless name

        [name.start_with?(don) ? 0 : 1, name.downcase]
      end
    end
  end
end
