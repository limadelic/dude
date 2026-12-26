require 'json'
require_relative 'start'
require_relative '../job/find'
require_relative '../transcript/dude_registry'
require_relative '../transcript/permission_mode'

module Dude
  module Dudes
    module ResumeFlags
      MODE = '--permission-mode'
      BYPASS = 'bypassPermissions'

      def self.flags(name, registry = default_registry, session = nil)
        settings(name, registry) + skip(session)
      end

      def self.settings(name, registry = default_registry)
        home = registry.known_rows.dig(name, 'home')
        files = existing(home)
        return [] if files.empty?

        ['--settings', Start.settings(home, files)]
      end

      def self.skip(session)
        skipped?(session) ? [Start::SKIP] : []
      end

      def self.skipped?(session)
        flags = job_flags(session)
        return skipped_words?(flags) if flags.any?

        transcript_mode(session) == BYPASS
      end

      def self.skipped_words?(flags)
        flags.include?(Start::SKIP) || bypass?(flags)
      end

      def self.transcript_mode(session)
        path = Dir.glob("#{Dir.home}/.claude/projects/*/#{session}.jsonl")
          .max_by { File.mtime(_1) }
        path && Transcript::PermissionMode.new(path).call
      end

      def self.bypass?(flags)
        flags.include?("#{MODE}=#{BYPASS}") ||
          flags.each_cons(2).include?([MODE, BYPASS])
      end

      def self.job_flags(session)
        path = job_path(session)
        path ? Array(JSON.parse(File.read(path))['respawnFlags']) : []
      rescue JSON::ParserError, SystemCallError
        []
      end

      def self.job_path(session)
        Job::Find.new('sessionId', session).call ||
          Job::Find.new('resumeSessionId', session).call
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
