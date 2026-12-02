require 'json'

module Dude
  module Dom
    class Unknown < StandardError; end

    class Sort
      def initialize(dom)
        @dom = dom
      end

      def call
        group(find_label).each_with_index do |job, index|
          File.write("#{job[:dir]}/order", (index + 1).to_s)
        end
      end

      private

      def find_label
        entries = Dir.glob("#{Dir.home}/dom/#{@dom}*")
        label = entries.find { |path| dom_entry?(path) }
        raise Unknown, "dom error: no ~/dom/#{@dom}*" unless label

        label
      end

      def dom_entry?(path)
        File.basename(path).match?(/\A#{Regexp.escape(@dom)}[^\w.-]+\z/)
      end

      def group(label)
        states = Dir.glob("#{Dir.home}/.claude/jobs/*/state.json")
        jobs = states.map { |path| job(File.dirname(path)) }
        group = jobs.select { |job| under?(job[:cwd], label) }
        group.sort_by { |job| rank(job) }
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

      def rank(job)
        return [2, job[:createdAt]] unless job[:name]

        [job[:name].start_with?(@dom) ? 0 : 1, job[:name].downcase]
      end
    end
  end
end
