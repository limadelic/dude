require_relative '../../claude'

module Dude
  module Dudes
    module Sleep
      def self.row(...) = Run.row(...)

      module Run
        def self.row = Row

        module Row
          def self.find(rows, session, name)
            refuse(name, of(rows, name))
            return unless session

            rows.find { |row| row['sessionId'] == session } ||
              rows.find { _1['id'] == session[0, 8] && _1['name'] == name }
          end

          def self.of(rows, name)
            rows.select { _1['name'] == name && _1['state'] != 'stopped' }
          end

          def self.session(rows, name, id)
            job = of(rows, name).first
            job&.dig('sessionId') || id
          end

          def self.refuse(name, jobs)
            return if jobs.size < 2

            ids = jobs.map { |job| job['id'] }.join(', ')
            raise Claude::Busy, "#{name} has #{jobs.size} sessions: #{ids}"
          end
        end
      end
    end
  end
end
