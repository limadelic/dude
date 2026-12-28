require_relative '../files'

module Dude
  class Uninstall
    class Backup
      def copy(from, to) = Files.cp(from, to)
    end
  end
end
