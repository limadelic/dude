require 'json'
require_relative '../../job/state_file'
require_relative '../../job/find'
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
          rename_sessions
          append_transcripts(json) if @lines
        end

        private

        def job_state
          job = job_path
          return {} unless job

          json = JSON.parse(File.read(job))
          Dude::Job::StateFile.new(job).merge(job_fields(json))
          json
        end

        def job_path
          Dude::Job::Find.new('sessionId', @id).call
        end

        def job_fields(json)
          return name_fields unless json.key?('respawnFlags')

          flags = json['respawnFlags']
          name_fields.merge('respawnFlags' => @flags.call(flags))
        end

        def rename_sessions
          sessions.each do |path|
            Dude::Job::StateFile.new(path).merge(name_fields)
          end
        end

        def append_transcripts(json)
          flags = json.fetch('respawnFlags', [])
          transcripts.each { |path|
            File.write(path, records(flags), mode: 'a')
          }
        end

        def records(flags)
          list = [
            { 'type' => 'custom-title', 'customTitle' => @new },
            { 'type' => 'agent-name', 'agentName' => @new }
          ]
          agent = changed_agent(flags)
          list << {
            'type' => 'agent-setting',
            'agentSetting' => agent
          } if agent
          list.map { |record| line(record) }.join
        end

        def line(fields)
          "#{JSON.generate(fields.merge('sessionId' => @id))}\n"
        end

        def changed_agent(flags)
          before = agent_before(flags)
          after = @flags.agent(before)
          after unless after == before
        end

        def agent_before(flags)
          index = flags.index('--agent')
          flags[index + 1] if index
        end

        def sessions
          Dir.glob("#{claude}/sessions/*.json").select do |path|
            JSON.parse(File.read(path))['sessionId'] == @id
          end
        end

        def transcripts
          Dir.glob("#{claude}/projects/*/#{@id}.jsonl").reject do |path|
            File.symlink?(path)
          end
        end

        def name_fields
          { 'name' => @new, 'nameSource' => 'user' }
        end

        def claude
          "#{Dir.home}/.claude"
        end
      end
    end
  end
end
