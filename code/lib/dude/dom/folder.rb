require_relative '../env'
require_relative '../files'

module Dude
  module Dom
    class Folder
      def initialize(files = Files)
        @files = files
      end

      def path = Env.here

      def link(links)
        @files.mkdir_p(dir)
        links.each { @files.symlink(_1, File.join(dir, _2)) }
      end

      private

      def dir = File.join(Env.home, 'dom')
    end
  end
end
