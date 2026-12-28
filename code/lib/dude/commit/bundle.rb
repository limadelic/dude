require 'pathname'

module Dude
  module Commit
    class Bundle
      def initialize(folder: Pathname.pwd)
        @folder = folder
      end

      def prefix
        gemfile? ? %w[bundle exec] : []
      end

      private

      def gemfile?
        @folder.ascend.any? { |dir| dir.join('Gemfile').file? }
      end
    end
  end
end
