module Dude
  module Local
    class Text
      def self.read(file)
        File.read(file)
      rescue SystemCallError
        ''
      end
    end
  end
end
