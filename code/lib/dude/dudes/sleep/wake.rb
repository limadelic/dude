require_relative '../claude'
require_relative 'run/id'
require_relative 'run/row'
require_relative 'parked'
require_relative '../resume_flags'
require_relative 'restore'
require_relative 'route'
require_relative '../birth/transcript_file'
require_relative 'unpark'

module Dude
  module Dudes
    module Sleep
      class Wake
        def initialize(name, session, folder, parked = Parked.new,
          registry = nil)
          @name = name
          @session = session
          @folder = folder
          @parked = parked
          @registry = registry
        end

        def call
          live = route.live
          return on_already(live) if live

          row = route.stopped
          return respawn(row) if row

          revive
        end

        private

        def route = @route ||= Route.new(@name, @session, @folder, @parked)

        def revive = Unpark.new(
          @name, @parked, @folder,
          @registry
        ).call || resume

        def on_already(row)
          Restore.new(@name, row['id'], @parked).call
          false
        end

        def respawn(row)
          Claude.start('respawn', row['id'], chdir: row['cwd'])
          row['id']
        end

        def resume
          raise Claude::Failed, 'no folder' unless @folder

          folder = File.expand_path(@folder)
          check_transcript
          Run::Id.launch(
            '--bg', '--name', @name, '--resume', @session,
            *ResumeFlags.flags(@name, registry, @session), chdir: folder
          )
        end

        def check_transcript
          return if Birth::TranscriptFile.new(@session).exist?

          raise Claude::Failed, "no transcript #{@session}"
        end

        def registry = @registry ||= ResumeFlags.default_registry
      end
    end
  end
end
