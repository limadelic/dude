require_relative '../files'

module Dude
  module Local
    class Text
      FIRST = /\A([ \t]*\n)+/
      LAST = /(\n[ \t]*)+\z/

      def self.read(file) = clean(Files.text(file) || '')

      def self.read!(file) = clean(Files.read(file))

      def self.write(path, text) = Files.write(path, trim(text))

      def self.clean(text) = text.dup.force_encoding('UTF-8').scrub

      def self.trim(text) = text.sub(FIRST, '').sub(LAST, "\n")
    end
  end
end
