require 'json'
require_relative '../../job/state_file'
require_relative '../../job/find'
require_relative '../../env'
require_relative '../../files'
require_relative 'renamed_flags'

module Dude
  module Dudes
    module Moves
      class SessionRename
        def initialize(id, new, homes, agents, lines: true)
          @id = id
          @new = new
          @lines = lines
          @flags = RenamedFlags.new(new, homes, agents)
        end

        def call
          return unless @id

          json = job_state
          retitle
          append(json) if @lines
        end

        private

        def job_state
          job = job_path
          return {} unless job

          json = JSON.parse(Files.read(job))
          Dude::Job::StateFile.new(job).merge(job_fields(json))
          json
        end

        def job_path
          Dude::Job::Find.session(@id)
        end

        def job_fields(json)
          return name_fields unless json.key?('respawnFlags')

          flags = json['respawnFlags']
          name_fields.merge('respawnFlags' => @flags.call(flags))
        end

        def retitle
          sessions.each do |path|
            Dude::Job::StateFile.new(path).merge(name_fields)
          end
        end

        def append(json)
          flags = json.fetch('respawnFlags', [])
          transcripts.each { |path|
            Files.write(path, records(flags), mode: 'a')
          }
        end

        def records(flags)
          list = name_records + [agent_record(flags)]
          list.compact.map { |record| line(record) }.join
        end

        def name_records
          [
            { 'type' => 'custom-title', 'customTitle' => @new },
            { 'type' => 'agent-name', 'agentName' => @new }
          ]
        end

        def agent_record(flags)
          agent = new_agent(flags)
          return unless agent

          { 'type' => 'agent-setting', 'agentSetting' => agent }
        end

        def line(fields)
          "#{JSON.generate(fields.merge('sessionId' => @id))}\n"
        end

        def new_agent(flags)
          before = agent_before(flags)
          after = @flags.agent(before)
          after unless after == before
        end

        def agent_before(flags)
          index = flags.index('--agent')
          flags[index + 1] if index
        end

        def sessions
          Files.glob("#{claude}/sessions/*.json").select do |path|
            JSON.parse(Files.read(path))['sessionId'] == @id
          end
        end

        def transcripts
          Files.glob("#{claude}/projects/*/#{@id}.jsonl").reject do |path|
            Files.symlink?(path)
          end
        end

        def name_fields
          { 'name' => @new, 'nameSource' => 'user' }
        end

        def claude
          Env.claude
        end
      end
    end
  end
end
