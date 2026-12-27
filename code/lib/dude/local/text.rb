module Dude
  module Local
    class Text
      def self.exist?(file) = File.exist?(file)

      def self.read(file)
        File.read(file).dup.force_encoding('UTF-8').scrub
      rescue SystemCallError
        ''
      end
    end
  end
end
