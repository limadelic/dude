require_relative 'start'
require_relative '../transcript/dude_registry'

module Dude
  module Dudes
    module ResumeFlags
      def self.flags(name, registry = default_registry)
        home = registry.known_rows.dig(name, 'home')
        return [] unless home

        files = existing(home)
        return [Start::SKIP] if files.empty?

        Start.flags(home, files)
      end

      def self.settings(name, registry = default_registry)
        flags(name, registry) - [Start::SKIP]
      end

      def self.existing(home)
        return [] unless home

        Start::FILES.select { |file| File.file?(File.join(home, file)) }
      end

      def self.default_registry
        Transcript::DudeRegistry.new.tap(&:load)
      end
    end
  end
end
