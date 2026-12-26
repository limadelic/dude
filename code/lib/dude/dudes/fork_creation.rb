require_relative 'claude'
require_relative 'fork_local'
require_relative 'fork_row'
require_relative 'fork_start'
require_relative 'fresh_jobs'
require_relative 'hush'
require_relative 'paint'
require_relative 'resume_flags'
require_relative 'start_folder'
require_relative 'transcript_wait'
require_relative '../dom/sort'

module Dude
  module Dudes
    class ForkCreation
      def initialize(dude, suffix, registry)
        @dude = dude
        @registry = registry
        @name = "#{dude.name} ⑂ #{suffix}"
        @row = ForkRow.new(@name, dude, suffix)
        @local = ForkLocal.new(@name)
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
        @row.add
        @local.make
        registry = ResumeFlags.default_registry
        @id = ForkStart.new(@name, folder, @dude, registry).call
        finish
      end

      def finish
        fail_same if @id == @dude.id
        @row.add(@id)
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

      def drop_row = @row.drop

      def drop_local = @local.drop

      def drop_jobs = @jobs.drop
    end
  end
end
