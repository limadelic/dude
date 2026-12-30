require_relative '../live'
require_relative '../../../files'

module Dude
  module Start
    class Uninstall
      class Eviction
        class Jobs
          def initialize(live = Live, paths = Files)
            @live = live
            @paths = paths
          end

          def reason(name, home, id)
            return 'claude agents cannot run' unless rows

            'runs now' if rows.any? { runs?(_1, name, home, id) }
          end

          private

          def rows = @rows ||= @live.rows

          def runs?(job, name, home, id)
            return false if job['state'] == 'stopped'

            job['name'] == name || same?(job, id) || inside?(job['cwd'], home)
          end

          def same?(job, id)
            !id.nil? && [job['id'], job['sessionId']].include?(id)
          end

          def inside?(cwd, home)
            return false if cwd.nil?

            "#{real(cwd)}/".start_with?("#{real(home)}/")
          end

          def real(path) = @paths.real(path) || path
        end
      end
    end
  end
end
