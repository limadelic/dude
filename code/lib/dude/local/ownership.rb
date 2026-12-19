require_relative 'folder'
require_relative 'location'
require_relative '../transcript/silo_registry'

module Dude
  module Local
    class Ownership
      def initialize(resolver)
        @resolver = resolver
      end

      def path
        found = @resolver.located
        found if found && (found == own || !borrowed.include?(found))
      end

      private

      def own
        return if @resolver.fork

        real(File.join(folder, Folder::ROOT)) if folder
      end

      def borrowed
        [*others, @resolver.don_local].compact.map { |file| real(file) }
      end

      def others
        Folder.new(@resolver.name, registry).other_paths
      end

      def folder = Folder.new(@resolver.name, registry).path

      def registry = @registry ||= Dude::Transcript::SiloRegistry.new.tap(&:load)

      def real(file) = Location.new(@resolver.home).real(file)
    end
  end
end
