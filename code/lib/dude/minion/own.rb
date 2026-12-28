require_relative '../files'
require_relative '../local/resolver'

module Dude
  class Minion
    class Own
      TOOLS = %w[Edit Write Read].freeze

      def initialize(name, resolver = Dude::Local::Resolver)
        @name = name
        @resolver = resolver
      end

      def local?(tool, input)
        TOOLS.include?(tool) && own?(input['file_path'])
      rescue StandardError
        false
      end

      private

      def own?(path)
        return false unless File.absolute_path?(path)

        own = Files.realdirpath(@resolver.path_of(@name))
        [path, File.expand_path(path)].all? { Files.realdirpath(_1) == own }
      end
    end
  end
end
