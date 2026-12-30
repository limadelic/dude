module Dude
  module Interface
    class Table
      def initialize(paths, hidden = [])
        @paths = paths
        @hidden = hidden
      end

      def words = @paths.keys

      def shown = words - @hidden

      def key?(word) = @paths.key?(word)

      def [](word)
        path = @paths.fetch(word)
        require_relative "../#{path}"
        klass(path)
      end

      private

      def klass(path)
        path.split('/').map { |part| part.split('_').map(&:capitalize).join }
          .inject(Dude) { |scope, name| scope.const_get(name) }
      end
    end
  end
end
