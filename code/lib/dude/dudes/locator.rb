require_relative '../env'
require_relative '../homes'
require_relative '../files'

module Dude
  module Dudes
    class Locator
      ROOT = 'CLAUDE.local.md'

      def initialize(home, base, files: Files)
        @home = home
        @base = base
        @files = files
      end

      def found
        [base_home, role_home, user_home].find { |path| dude?(path) }
      end

      def idol
        role_home if @files.directory?(role_home)
      end

      def owner
        [beside_home, base_home].find do |path|
          @files.exist?(File.join(path, ROOT))
        end
      end

      private

      def role = @base.split('.').last.to_s

      def base_home = Homes.existing(@home, @base, files: @files)

      def role_home = Homes.existing(@home, role, files: @files)

      def user_home = Homes.existing(Env.home, role, files: @files)

      def beside_home = File.join(File.dirname(@home), @base)

      def dude?(dir)
        @files.directory?(dir) || @files.exist?(File.join(dir, ROOT))
      end
    end
  end
end
