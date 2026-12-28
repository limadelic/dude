require 'json'
require_relative '../../helpers/registry'
require_relative '../../job/reader'
require_relative '../../uninstall/real_path'
require_relative '../../loops/agents'
require_relative 'strays'
require_relative 'twin_groups'
require_relative '../../terminal'

module Dude
  module Dudes
    def self.twins(...) = Lists.twins(...)

    module Lists
      def self.twins(...) = Twins.new(...)

      class Twins
        def run
          rows = Loops::Agents.new.rows('--all')
          jobs = Job::Reader.new.call
          Terminal.puts JSON.pretty_generate(
            twins: TwinGroups.new(rows, jobs).call,
            strays: Strays.new(rows, jobs, doms).call
          )
        rescue Claude::Missing => e
          Terminal.abort e.message
        end

        private

        def doms
          Helpers::Registry.loaded.doms.values.map do |dom|
            folder(dom['label'])
          end
        end

        def folder(label)
          path = File.expand_path(label)
          Uninstall::RealPath.folder(path)
        end
      end
    end
  end
end
