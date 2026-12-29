require_relative 'birth/start'
require_relative '../files'
require_relative 'resume/skip_flag'
require_relative '../local/session'
require_relative '../transcript/dude_registry'

module Dude
  module Dudes
    module ResumeFlags
      Start = Birth::Start
      FILES = Birth::Start::FILES
      SkipFlag = Resume::SkipFlag

      DudeRegistry = Transcript::DudeRegistry

      def self.flags(name, registry, session,
        skip: SkipFlag.new(session))
        settings(name, registry) + skip.call
      end

      def self.settings(name, registry)
        home, files = home_of(name, registry)
        files = existing(home, files)
        return [] if files.empty?

        ['--settings', Start.settings(home, files)]
      end

      def self.home_of(name, registry)
        row = registry.known_rows.fetch(name, {})
        return [row['home'], FILES] unless row['parent']

        [registry.known_rows.dig(row['parent'], 'home'), ['CLAUDE.md']]
      end

      def self.existing(home, files)
        return [] unless home

        files.select { |file| Files.file?(File.join(home, file)) }
      end

      def self.loaded
        DudeRegistry.new.tap(&:load)
      end
    end
  end
end
