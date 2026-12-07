require 'json'
require_relative 'transcript'

module Dude
  module Loops
    class Schedule
      def initialize(dir, session_id)
        @dir = dir
        @session_id = session_id
      end

      def call
        tasks = carry
        paths = Dir.glob("#{Dir.home}/.claude/projects/*/#{@session_id}.jsonl")
        Transcript.new(paths.first).replay(tasks) if paths.any?
        tasks.values.uniq
      end

      private

      def carry
        record = last_carry
        Array(record&.dig('attachment', 'tasks')).to_h do |task|
          [task['id'], task.slice('cron', 'prompt')]
        end
      end

      def last_carry
        line = carry_line
        line && JSON.parse(line)
      rescue Errno::ENOENT
        nil
      end

      def carry_line
        found = nil
        File.foreach("#{@dir}/parent-transcript.jsonl") do |line|
          found = line if line.include?('session_cron_carry')
        end
        found
      end
    end
  end
end
