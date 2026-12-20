require 'json'
require_relative '../job/state_file'

module Dude
  module Silo
    class SessionRename
      def initialize(id, new, homes, agents)
        @id = id
        @new = new
        @homes = homes
        @agents = agents
      end

      def call
        job = job_path
        json = job ? JSON.parse(File.read(job)) : {}
        Dude::Job::StateFile.new(job).merge(job_fields(json)) if job
        rename_sessions
        append_transcripts(json.fetch('respawnFlags', []))
      end

      private

      def job_path
        Dir.glob("#{claude}/jobs/*/state.json").find do |path|
          JSON.parse(File.read(path))['sessionId'] == @id
        end
      end

      def job_fields(json)
        return name_fields unless json.key?('respawnFlags')

        flags = json['respawnFlags']
        name_fields.merge('respawnFlags' => renamed_flags(flags))
      end

      def renamed_flags(flags)
        ['', *flags].each_cons(2).map do |previous, flag|
          renamed(previous, flag)
        end
      end

      def renamed(previous, flag)
        return @new if previous == '--name'
        return agent(flag) if previous == '--agent'
        return new_home(flag) if previous == '--add-dir'

        flag
      end

      def new_home(path)
        old = @homes.keys.find { |home| File.identical?(path, home) }
        old ? @homes[old] : path
      end

      def agent(name)
        @agents.fetch(name, name)
      end

      def rename_sessions
        sessions.each do |path|
          Dude::Job::StateFile.new(path).merge(name_fields)
        end
      end

      def append_transcripts(flags)
        transcripts.each { |path| File.write(path, records(flags), mode: 'a') }
      end

      def records(flags)
        list = [
          { 'type' => 'custom-title', 'customTitle' => @new },
          { 'type' => 'agent-name', 'agentName' => @new }
        ]
        agent = changed_agent(flags)
        list << { 'type' => 'agent-setting', 'agentSetting' => agent } if agent
        list.map { |record| line(record) }.join
      end

      def line(fields)
        "#{JSON.generate(fields.merge('sessionId' => @id))}\n"
      end

      def changed_agent(flags)
        before = agent_before(flags)
        after = agent(before)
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
