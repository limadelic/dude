require 'json'
require_relative 'transcript'

module Dude
  module Loops
    class Schedule
      CARRY = 'session_cron_carry'

      def initialize(dir, session_id, parent_id)
        @dir = dir
        @session_id = session_id
        @parent_id = parent_id
      end

      def call
        tasks = carry
        transcript(@session_id)&.replay(tasks)
        transcript(@parent_id)&.drop(tasks)
        tasks.values.uniq
      end

      private

      def transcript(id)
        return unless id

        path = Dir.glob("#{Dir.home}/.claude/projects/*/#{id}.jsonl").first
        Transcript.new(path) if path
      end

      def carry
        tasks = {}
        File.foreach(parent_path) { |line| tasks = track(tasks, line) }
        tasks
      rescue Errno::ENOENT
        {}
      end

      def parent_path
        "#{@dir}/parent-transcript.jsonl"
      end

      def track(tasks, line)
        return carried(line) if line.include?(CARRY)
        return tasks unless line.include?('Cron')

        tasks.except(deleted_id(line))
      end

      def carried(line)
        tasks = Array(JSON.parse(line).dig('attachment', 'tasks'))
        tasks.to_h { |task| [task['id'], task.slice('cron', 'prompt')] }
      end

      def deleted_id(line)
        content = JSON.parse(line).dig('message', 'content')
        calls = Array(content).grep(Hash)
        calls.find { |item| item['name'] == 'CronDelete' }&.dig('input', 'id')
      rescue JSON::ParserError
        nil
      end
    end
  end
end
