require 'json'
require_relative '../../../env'
require_relative '../../../files'
require_relative '../unknown'
require_relative '../../no_dude'
require_relative '../../roster/reader'
require_relative '../../../claude/job/state_file'
require_relative '../../../claude/job/find'
require_relative 'label'

module Dude
  module Dudes
    module Dom
      module Jobs
        class Move
          NoDude = Dudes::NoDude
          include Claude::Job
          Reader = Roster::Reader

          def initialize(dom, name, place: nil, job: nil, id: nil)
            @dom = dom
            @name = name
            @place = place
            @job = job
            @id = id
          end

          def call
            label = @place || link
            state_path = job_path
            id = session_id(state_path)
            relocate(label, state_path, id)
          end

          def live? = !!(@job || found)

          def check
            id = session_id(job_path)
            source_for(id) if moving?(@place || link, id)
          end

          private

          def link
            Label.new(@dom, Reader.new.tap(&:load)).call
          end

          def session_id(state_path)
            json = JSON.parse(Files.read(state_path))
            json['resumeSessionId'] || json['sessionId']
          end

          def moving?(label, id)
            !Files.exist?(transcript(label, id))
          end

          def transcript(label, id)
            "#{target_for(label)}/#{id}.jsonl"
          end

          def relocate(label, state_path, id)
            move(id, target_for(label)) if moving?(label, id)
            update(state_path, state_fields(label, transcript(label, id)))
            sessions(id).each { |path| update(path, live_fields(label)) }
          end

          def target_for(label)
            "#{claude}/projects/#{label.gsub(%r{[/.]}, '-')}"
          end

          def state_fields(label, transcript)
            {
              'cwd' => label, 'originCwd' => label, 'linkScanPath' => transcript
            }
          end

          def live_fields(label)
            { 'cwd' => label, 'nameSource' => 'user' }
          end

          def claude
            Env.claude
          end

          def job_path
            return StateFile.path(@job) if @job

            found || missing
          end

          def found
            Find.new('name', @name).call || Find.new('sessionId', @id).call
          end

          def missing
            registry = Reader.new.tap(&:load)
            raise Unknown, "#{@name} is off" if registry.roster.key?(@name)

            raise NoDude.named(@name, registry)
          end

          def move(id, target)
            source = source_for(id)
            Files.mkdir_p(target)
            relink(source, "#{target}/#{id}.jsonl")
            dir = "#{File.dirname(source)}/#{id}"
            relink(dir, "#{target}/#{id}") if Files.directory?(dir)
          end

          def source_for(id)
            source = Files.glob(
              "#{claude}/projects/*/#{id}.jsonl"
            ).find do |path|
              !Files.symlink?(path)
            end
            raise Unknown, "no transcript for #{id}" unless source

            source
          end

          def relink(from, to)
            Files.mv(from, to)
            Files.symlink(to, from)
          end

          def update(path, changes)
            StateFile.new(path).merge(changes)
          end

          def sessions(id)
            Files.glob("#{claude}/sessions/*.json").select do |path|
              JSON.parse(Files.read(path))['sessionId'] == id
            end
          end
        end
      end
    end
  end
end
