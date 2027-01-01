module Dude
  module Dudes
    module Birth
      module Forks
        class LocalPath
          PATTERN = /\ACLAUDE\.local\.(.+)\.md\z/

          def self.path(folder, fork)
            File.join(folder, "CLAUDE.local.#{fork}.md")
          end

          def self.fork_of(file)
            File.basename(file)[PATTERN, 1]
          end
        end
      end
    end
  end
end
