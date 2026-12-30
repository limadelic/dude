require_relative '../../../files'

module Dude
  module Interface
    module Commands
      module Notes
        Path = Struct.new(:path) do
          def present? = Files.file?(path)

          def text = Files.binread(path)
        end
      end
    end
  end
end
