module Dude
  module Dom
    def self.rank(...) = Jobs.rank(...)

    module Jobs
      def self.rank = Rank

      module Rank
        def self.of(name, don, created_at: nil)
          return [2, created_at] unless name

          [(don && name.match?(/\A#{Regexp.escape(don)}\b/)) ? 0 : 1, name]
        end
      end
    end
  end
end
