require 'pathname'
require_relative '../files'

module Dude
  module Commit
    class Bundle
      def prefix
        gemfile? ? %w[bundle exec] : []
      end

      private

      def gemfile?
        Pathname.pwd.ascend.any? { |dir| Files.file?(dir.join('Gemfile')) }
      end
    end
  end
end
