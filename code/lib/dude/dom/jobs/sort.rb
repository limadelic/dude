require_relative '../../files'
require_relative '../../job/reader'
require_relative '../../transcript/dude_registry'
require_relative '../don_name'
require_relative 'label'
require_relative 'place'
require_relative 'rank'
require_relative 'repair'

module Dude
  module Dom
    def self.sort(...) = Jobs.sort(...)

    module Jobs
      def self.sort(...) = Sort.new(...)

      class Sort
        def initialize(dom)
          @dom = dom
        end

        def call
          registry = Transcript::DudeRegistry.new.tap(&:load)
          label = Label.new(@dom, registry).call
          Repair.new(@dom, registry, label).call
          number(group(label, registry))
        end

        private

        def number(jobs)
          jobs.each_with_index do |job, index|
            Files.write("#{job[:dir]}/order", (index + 1).to_s)
          end
        end

        def jobs_in(label)
          Job::Reader.new.call.select { |job| Place.inside?(job[:cwd], label) }
        end

        def group(label, registry)
          don = DonName.new(@dom, registry).call
          jobs_in(label).sort_by do |job|
            Rank.of(job[:name], don, created_at: job[:createdAt])
          end
        end
      end
    end
  end
end
