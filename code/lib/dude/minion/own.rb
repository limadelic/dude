require_relative '../env'
require_relative '../files'
require_relative '../local/resolver'

module Dude
  class Minion
    class Own
      Resolver = Local::Resolver

      TOOLS = %w[Edit Write Read].freeze

      def initialize(name)
        @name = name
      end

      def local?(tool, input)
        TOOLS.include?(tool) && own?(input['file_path'])
      rescue StandardError
        false
      end

      private

      def own?(path)
        return false unless File.absolute_path?(path)

        own = Files.realdirpath(Resolver.path_of(@name))
        [path, Env.expand(path)].all? { Files.realdirpath(_1) == own }
      end
    end
  end
end
