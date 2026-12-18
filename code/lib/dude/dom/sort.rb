require 'json'
require_relative 'don'
require_relative 'label'
require_relative 'rank'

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
        don = Don.new(label).name || @dom
        group.sort_by { |job| Rank.of(job[:name], job[:createdAt], don) }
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
    end
  end
end
