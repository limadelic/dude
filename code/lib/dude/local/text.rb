require_relative '../files'

module Dude
  module Local
    def self.text = Text

    class Text
      def self.exist?(file) = Files.exist?(file)

      def self.read(file) = clean(Files.text(file) || '')

      def self.read!(file) = clean(Files.read(file))

      def self.clean(text) = text.dup.force_encoding('UTF-8').scrub
    end
  end
end
