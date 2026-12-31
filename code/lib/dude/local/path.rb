require_relative '../files'

module Dude
  module Local
    Path = Struct.new(:path) do
      def present? = Files.file?(path)

      def text = Files.binread(path)
    end
  end
end
