require 'fileutils'
require 'tmpdir'
require_relative 'claude'
require_relative 'fork_start'
require_relative 'fresh_jobs'
require_relative 'hush'
require_relative 'paint'
require_relative 'resume_flags'
require_relative 'roster'
require_relative 'start_folder'
require_relative 'transcript_wait'
require_relative '../dom/sort'
require_relative '../local/resolver'

module Dude
  module Dudes
    class ForkCreation
      def initialize(dude, suffix, registry)
        @dude = dude
        @suffix = suffix
        @registry = registry
        @name = "#{dude.name} ⑂ #{suffix}"
      end

      def call
        @jobs = FreshJobs.new(@name, FreshJobs.ids)
        Hush.run { attempt { make } }
      end

      private

      def attempt
        yield
        true
      rescue StandardError, SignalException => e
        quit(e)
      end

      def make
        Roster.new.add('silos', @name, row)
        local
        registry = ResumeFlags.default_registry
        @id = ForkStart.new(@name, folder, @dude, registry).call
        finish
      end

      def finish
        fail_same if @id == @dude.id
        Roster.new.add('silos', @name, row(@id))
        raise Claude::Failed, "no transcript for #{@name}" unless wait

        beside
        puts "made: #{@name}"
      end

      def wait = TranscriptWait.new(@id).call

      def fail_same
        raise Claude::Failed, "#{@name} got no own session"
      end

      def beside
        color = Paint.job_of(@dude.id)&.dig(:color)
        Paint.new(@id, color).call if color
        Dom::Sort.new(@dude.dom).call if @dude.dom
      end

      def folder
        home = StartFolder.of(@dude.name, @dude.dom, @registry)
        raise Claude::Failed, 'no folder' unless home

        File.expand_path(home)
      end

      def local
        path = Local::Resolver.path_of(@name, known: true)
        return unless path && File.directory?(File.dirname(path))
        return if File.exist?(path)

        File.write(path, "# #{@name}\n")
        @made_local = path
      end

      def row(id = nil)
        {
          'dom' => @dude.dom, 'parent' => @dude.name, 'fork' => @suffix,
          'id' => id
        }.compact
      end

      def quit(error)
        undo
        raise error if error.is_a?(Claude::Missing)
        return interrupt if error.is_a?(SignalException)

        warn "failed: #{@name}: #{error.message}"
        false
      end

      def interrupt
        warn 'failed: interrupted'
        exit 1
      end

      def undo
        Hush.quiet
        Hush.each(%i[drop_row drop_local drop_jobs]) { send(_1) }
      end

      def drop_row = Roster.new.drop('silos', @name)

      def drop_local
        return unless @made_local

        FileUtils.mv(@made_local, Dir.mktmpdir)
      end

      def drop_jobs = @jobs.drop
    end
  end
end
