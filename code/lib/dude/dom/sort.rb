require 'json'
require_relative 'label'

module Dude
  module Dom
    class Sort
      def initialize(dom)
        @dom = dom
      end

      def call
        label = Label.new(@dom).call
        group(label).each_with_index do |job, index|
          File.write("#{job[:dir]}/order", (index + 1).to_s)
        end
      end

      private

      def group(label)
        states = Dir.glob("#{Dir.home}/.claude/jobs/*/state.json")
        jobs = states.map { |path| job(File.dirname(path)) }
        group = jobs.select { |job| under?(job[:cwd], label) }
        don = don(label)
        group.sort_by { |job| rank(job, don) }
      end

      def don(label)
        file = "#{label}/CLAUDE.md"
        return @dom unless File.exist?(file)

        File.read(file)[%r{^\|\s*@(\S+)\s*\|\s*don\s*\|}, 1] || @dom
      end

      def under?(cwd, label)
        cwd == label || cwd.to_s.start_with?("#{label}/")
      end

      def job(dir)
        state = JSON.parse(File.read("#{dir}/state.json"))
        {
          dir: dir, cwd: state['cwd'], name: state['name'],
          createdAt: state['createdAt']
        }
      end

      def rank(job, don)
        return [2, job[:createdAt]] unless job[:name]

        [job[:name].start_with?(don) ? 0 : 1, job[:name].downcase]
      end
    end
  end
end
