require_relative '../../claude'

module Dude
  module Dudes
    module Sleep
      module Run
        module Row
          def self.find(rows, session, name)
            refuse(of(rows, name))
            return unless session

            rows.find { |row| row['sessionId'] == session } ||
              rows.find { _1['id'] == session[0, 8] && _1['name'] == name }
          end

          def self.of(rows, name)
            rows.select { |row| row['name'] == name && row['state'] != 'stopped' }
          end

          def self.session(rows, name, id)
            job = of(rows, name).first
            job&.dig('sessionId') || id
          end

          def self.refuse(jobs)
            return if jobs.size < 2

            ids = jobs.map { |job| job['id'] }.join(', ')
            raise Claude::Busy, "#{jobs.size} sessions: #{ids}"
          end
        end
      end
    end
  end
end
