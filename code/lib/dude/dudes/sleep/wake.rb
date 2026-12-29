require_relative '../claude'
require_relative 'run/id'
require_relative 'run/row'
require_relative 'parked'
require_relative '../resume_flags'
require_relative 'restore'
require_relative 'route'
require_relative '../birth/transcript_file'
require_relative '../birth/start_folder'
require_relative '../parentage'
require_relative 'unpark'

module Dude
  module Dudes
    module Sleep
      class Wake
        TranscriptFile = Birth::TranscriptFile
        StartFolder = Birth::StartFolder
        Parentage = Dudes::Parentage
        Id = Run::Id
        Failed = Claude::Failed
        Named = Claude::Named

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

        def route = @route ||= Route.new(@name, @session)

        def revive = Unpark.new(
          @name, @parked, @folder,
          @registry
        ).call || resume

        def on_already(row)
          Restore.new(@name, row['id'], @parked).call
          false
        end

        def respawn(row)
          Claude.start('respawn', row['id'], chdir: folder_of(row))
          row['id']
        end

        def folder_of(row)
          dom = Parentage.new(registry.known_rows).dom(@name)
          (dom && StartFolder.of(@name, dom, registry)) || row['cwd']
        end

        def resume
          raise Failed, 'no folder' unless @folder

          folder = File.expand_path(@folder)
          verify
          Id.launch(
            '--bg', '--name', @name, '--resume', @session,
            *ResumeFlags.flags(@name, registry, @session), chdir: folder
          )
        end

        def verify
          return if TranscriptFile.new(@session).exist?

          raise Named, "#{@name} has no session to bring back"
        end

        def registry = @registry ||= ResumeFlags.loaded
      end
    end
  end
end
