require_relative '../../files'

module Dude
  module Local
    module Section
      class Title
        def self.line(name) = "# #{name}\n"

        def initialize(path, old, new)
          @path = path
          @old = old
          @new = new
        end

        def call
          return unless Files.exist?(@path)

          text = Files.read(@path, encoding: 'UTF-8')
          old = Title.line(@old)
          return unless text.start_with?(old)

          Files.write(@path, Title.line(@new) + text.delete_prefix(old))
        end
      end
    end
  end
end
