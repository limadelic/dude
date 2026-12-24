require_relative '../job/reader'
require_relative '../transcript/silo_registry'
require_relative 'don_name'
require_relative 'label'
require_relative 'rank'

module Dude
  module Dom
    class Sort
      def initialize(dom)
        @dom = dom
      end

      def call
        registry = Transcript::SiloRegistry.new.tap(&:load)
        label = Label.new(@dom, registry).call
        group(label, registry).each_with_index do |job, index|
          File.write("#{job[:dir]}/order", (index + 1).to_s)
        end
      end

      private

      def group(label, registry)
        group = Job::Reader.new.call.select { |job| under?(job[:cwd], label) }
        don = DonName.new(@dom, registry).call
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
