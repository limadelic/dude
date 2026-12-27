require_relative 'birth/start'
require_relative 'resume/disk'
require_relative 'resume/skip_flag'
require_relative '../local/session'
require_relative '../transcript/dude_registry'

module Dude
  module Dudes
    module ResumeFlags
      def self.flags(name, registry, session,
        skip: Resume::SkipFlag.new(session))
        settings(name, registry) + skip.call
      end

      def self.settings(name, registry)
        home, files = home_of(name, registry)
        files = existing(home, files, Resume::Disk.new)
        return [] if files.empty?

        ['--settings', Birth::Start.settings(home, files)]
      end

      def self.home_of(name, registry)
        row = registry.known_rows.fetch(name, {})
        return [row['home'], Birth::Start::FILES] unless row['parent']

        [registry.known_rows.dig(row['parent'], 'home'), ['CLAUDE.md']]
      end

      def self.existing(home, files, disk)
        return [] unless home

        files.select { |file| disk.file?(File.join(home, file)) }
      end

      def self.loaded
        Transcript::DudeRegistry.new.tap(&:load)
      end
    end
  end
end
