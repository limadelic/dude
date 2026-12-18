require_relative '../job/reader'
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
        group = Job::Reader.new.call.select { |job| under?(job[:cwd], label) }
        don = Don.new(label).name || @dom
        group.sort_by do |job|
          Rank.of(job[:name], don, created_at: job[:createdAt])
        end
      end

      def under?(cwd, label)
        cwd == label || cwd.to_s.start_with?("#{label}/")
      end
    end
  end
end
