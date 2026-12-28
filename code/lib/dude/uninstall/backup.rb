require_relative '../files'

module Dude
  class Uninstall
    class Backup
      def initialize(files: Files)
        @files = files
      end

      def copy(from, to) = @files.cp(from, to)
    end
  end
end
