require_relative '../../claude/cli'
require_relative 'run/id'
require_relative 'run/row'
require_relative 'parked'
require_relative 'run/resume_flags'
require_relative 'restore'
require_relative 'route'
require_relative '../../claude/transcript/record'
require_relative '../birth/start_folder'
require_relative '../parentage'
require_relative '../../dom/jobs/move'
require_relative '../../dom/jobs/sort'
require_relative '../hush'
require_relative '../../dom/unknown'
require_relative 'unpark'

module Dude
  module Dudes
    module Sleep
      class Wake
        ResumeFlags = Run::ResumeFlags
        Cli = Claude::Cli
        Record = Claude::Transcript::Record
        StartFolder = Birth::StartFolder
        Parentage = Dudes::Parentage
        Move = Dom::Jobs::Move
        Sort = Dom::Jobs::Sort
        Hush = Dudes::Hush
        Unknown = Dom::Unknown
        Id = Run::Id
        Failed = Claude::Failure::Failed
        Named = Claude::Failure::Named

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
          return sorted { respawn(row) } if row

          sorted { revive }
        end

        private

        def sorted
          woken = yield
          Hush.attempt { Sort.new(dom).call } if dom
          woken
        end

        def route = @route ||= Route.new(@name, @session)

        def revive
          Unpark.new(@name, @parked, @folder, @registry).call || resume
        end

        def on_already(row)
          Restore.new(@name, row['id'], @parked).call
          false
        end

        def respawn(row)
          folder = folder_of(row)
          move(row['id'], folder) if dom && folder != row['cwd']
          Cli.start('respawn', row['id'], chdir: folder)
          row['id']
        end

        def move(job, folder)
          Move.new(dom, @name, place: folder, job: job).call
        rescue Unknown => e
          raise Failed, e.message
        end

        def folder_of(row)
          (dom && StartFolder.of(@name, dom, registry)) || row['cwd']
        end

        def dom = Parentage.new(registry.known_rows).dom(@name)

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
          return if Record.new(@session).exist?

          raise Named, "#{@name} has no session to bring back"
        end

        def registry = @registry ||= ResumeFlags.loaded
      end
    end
  end
end
