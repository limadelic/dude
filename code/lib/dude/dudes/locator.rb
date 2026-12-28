require_relative '../env'
require_relative '../homes'
require_relative '../files'

module Dude
  module Dudes
    def self.locator(...) = Locator.new(...)

    class Locator
      ROOT = 'CLAUDE.local.md'

      def initialize(home, base)
        @home = home
        @base = base
      end

      def found
        [base_home, role_home, user_home].find { |path| dude?(path) }
      end

      def idol
        role_home if Files.directory?(role_home)
      end

      def owner
        [beside_home, base_home].find do |path|
          Files.exist?(File.join(path, ROOT))
        end
      end

      private

      def role = @base.split('.').last.to_s

      def base_home = Homes.existing(@home, @base)

      def role_home = Homes.existing(@home, role)

      def user_home = Homes.existing(Env.home, role)

      def beside_home = File.join(File.dirname(@home), @base)

      def dude?(dir)
        Files.directory?(dir) || Files.exist?(File.join(dir, ROOT))
      end
    end
  end
end
