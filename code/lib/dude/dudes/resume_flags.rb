require 'json'
require_relative 'start'
require_relative '../job/find'
require_relative '../local/session'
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

      def self.default_mode
        path = File.join(Local::Session.home, 'settings.json')
        return 'default' unless File.file?(path)

        mode_text(JSON.load_file(path))
      rescue JSON::ParserError, SystemCallError
        :unknown
      end

      def self.mode_text(data)
        return :unknown unless data.is_a?(Hash)

        perms = data.fetch('permissions', {})
        return :unknown unless perms.is_a?(Hash)

        mode = perms.fetch('defaultMode', 'default')
        mode.is_a?(String) ? mode : :unknown
      end

      def self.mode_of(flags)
        flags.each_cons(2) { |flag, word| return word if flag == MODE }
        flags.each do |word|
          return word.delete_prefix("#{MODE}=") if word.start_with?("#{MODE}=")
        end
        nil
      end

      def self.skip(session)
        skipped?(session) ? [Start::SKIP] : []
      end

      def self.skipped?(session)
        return false unless session
        return false if broken?(session)

        flags = job_flags(session)
        return skip_words?(flags) if flags

        file_mode(session) == BYPASS
      end

      def self.skip_words?(flags)
        flags.include?(Start::SKIP) || bypass?(flags)
      end

      def self.file_mode(session)
        path = Dir.glob("#{Dir.home}/.claude/projects/*/#{session}.jsonl")
          .max_by { mtime(_1) }
        path && Transcript::PermissionMode.new(path).call
      end

      def self.mtime(path)
        File.mtime(path)
      rescue SystemCallError
        Time.at(0)
      end

      def self.bypass?(flags)
        flags.include?("#{MODE}=#{BYPASS}") ||
          flags.each_cons(2).include?([MODE, BYPASS])
      end

      def self.job_flags(session)
        state = read_job(job_path(session))
        state&.key?('respawnFlags') ? Array(state['respawnFlags']) : nil
      end

      def self.read_job(path)
        path && JSON.parse(File.read(path))
      rescue JSON::ParserError, SystemCallError
        nil
      end

      def self.broken?(session)
        return false if job_path(session)

        path = own_path(session)
        File.file?(path) && !parsed?(path)
      end

      def self.parsed?(path)
        JSON.parse(File.read(path))
        true
      rescue JSON::ParserError, SystemCallError
        false
      end

      def self.own_path(session)
        "#{Dir.home}/.claude/jobs/#{session[0, 8]}/state.json"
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
