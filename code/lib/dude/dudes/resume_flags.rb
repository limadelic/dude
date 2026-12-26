require_relative 'start'
require_relative '../transcript/dude_registry'

module Dude
  module Dudes
    module ResumeFlags
      def self.settings(name, registry = default_registry)
        home = registry.known_rows.dig(name, 'home')
        files = existing(home)
        return [] if files.empty?

        ['--settings', Start.settings(home, files)]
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
