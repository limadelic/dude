require 'pathname'

module Dude
  module Commit
    class Bundle
      def prefix
        gemfile? ? %w[bundle exec] : []
      end

      private

      def gemfile?
        Pathname.pwd.ascend.any? { |dir| dir.join('Gemfile').file? }
      end
    end
  end
end
