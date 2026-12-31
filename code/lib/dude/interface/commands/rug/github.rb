require_relative '../../../shell'

module Dude
  module Interface
    module Commands
      class Rug
        class Github
          REPO = %r{\A[\w-]+/(?!\.\.?\z)[\w.-]+\z}
          Unreachable = Class.new(StandardError)
          DOWN = [6, 7, 28].freeze

          def file(repo, path)
            return unless repo.match?(REPO)

            raw(repo, path) || api(repo, path)
          end

          private

          def raw(repo, path)
            url = "https://raw.githubusercontent.com/#{repo}/HEAD/#{path}"
            fetch('curl', '-fsSL', '--max-time', '10', url)
          end

          def api(repo, path)
            accept = 'Accept: application/vnd.github.raw'
            fetch('gh', 'api', '-H', accept, "repos/#{repo}/contents/#{path}")
          end

          def fetch(*argv)
            out, _err, status = Shell.capture3(*argv)
            return out if status&.success?
            raise Unreachable if DOWN.include?(status&.exitstatus)
          end
        end
      end
    end
  end
end
