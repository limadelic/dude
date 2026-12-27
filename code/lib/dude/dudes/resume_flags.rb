require_relative 'birth/start'
require_relative 'resume/disk'
require_relative 'resume/skip_flag'
require_relative '../local/session'
require_relative '../transcript/dude_registry'

module Dude
  module Dudes
    module ResumeFlags
      MODE = '--permission-mode'

      def self.flags(name, registry = default_registry, session = nil,
        skip: Resume::SkipFlag.new(session))
        settings(name, registry) + skip.call
      end

      def self.settings(name, registry = default_registry,
        disk: Resume::Disk.new)
        home = registry.known_rows.dig(name, 'home')
        files = existing(home, disk)
        return [] if files.empty?

        ['--settings', Birth::Start.settings(home, files)]
      end

      def self.mode_of(flags)
        flags.each_cons(2) { |flag, word| return word if flag == MODE }
        flags.each do |word|
          return word.delete_prefix("#{MODE}=") if word.start_with?("#{MODE}=")
        end
        nil
      end

      def self.existing(home, disk)
        return [] unless home

        Birth::Start::FILES.select { |file| disk.file?(File.join(home, file)) }
      end

      def self.default_registry
        Transcript::DudeRegistry.new.tap(&:load)
      end
    end
  end
end
