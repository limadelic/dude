require_relative '../files'

module Dude
  module Dudes
    module Place
      OLD = 'silos'
      NEW = 'dudes'
      INSIDE = %r{/\.claude/(?:silos|dudes)/[^/]+(?:/.*)?\z}

      def self.make(folder, name) = File.join(folder, '.claude', NEW, name)

      def self.home_of?(folder, name)
        make(File.dirname(folder, 3), name) == folder
      end

      def self.old(folder, name) = File.join(folder, '.claude', OLD, name)

      def self.all(folder, name) = [old(folder, name), make(folder, name)]

      def self.existing(folder, name)
        was = old(folder, name)
        new = make(folder, name)
        Files.exist?(was) && !Files.exist?(new) ? was : new
      end

      def self.start(path) = path.sub(INSIDE, '')

      def self.home?(path)
        [OLD, NEW].include?(File.basename(File.dirname(path)))
      end
    end
  end
end
