require 'json'
require_relative '../../helpers'
require_relative '../../job/reader'
require_relative '../../loops/agents'

module Dude
  module Dudes
    module Lists
      class Twins
        KEYS = %w[name sessionId pid state status cwd startedAt]

        def run
          puts JSON.pretty_generate(twins:, strays:)
        rescue Claude::Missing => e
          abort "failed: #{e.message}"
        end

        private

        def twins
          groups = rows.group_by { |row| row['name'].to_s.strip }
          groups.select { |_, group| sessions(group).size > 1 }
            .map { |name, group| { name:, sessions: group.map { twin(_1) } } }
        end

        def sessions(group) = group.map { |row| row['sessionId'] }.uniq

        def twin(row)
          row.slice(*KEYS).merge('color' => job(row)&.dig(:color))
        end

        def strays
          rows.filter_map do |row|
            cwd = job(row)&.dig(:cwd) || row['cwd']
            next if doms.include?(cwd)

            row.slice('name', 'sessionId', 'state').merge('cwd' => cwd)
          end
        end

        def rows = @rows ||= Loops::Agents.new.rows('--all')

        def jobs = @jobs ||= Job::Reader.new.call

        def job(row)
          jobs.find { |job| job[:sessionId] == row['sessionId'] }
        end

        def doms
          @doms ||= Helpers.registry.doms.values
            .map { |dom| File.expand_path(dom['label']) }
        end
      end
    end
  end
end
