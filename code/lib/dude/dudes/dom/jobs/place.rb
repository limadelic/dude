require_relative '../../../env'
require_relative '../../../files'

module Dude
  module Dudes
    module Dom
      module Jobs
        class Place
          def self.inside?(folder, root)
            return folder == root if home?(root)

            folder == root || folder.to_s.start_with?("#{root}/")
          end

          def self.home?(root) = [Env.home, Files.real(Env.home)].include?(root)

          def initialize(label, path)
            @label = label
            @roots = path ? roots(Env.expand(path)) : []
          end

          def of(folder)
            root = @roots.find { |path| Place.inside?(folder, path) }
            @label + folder.delete_prefix(root) if root
          end

          private

          def roots(path)
            Files.exist?(path) ? [path, Files.realpath(path)].uniq : [path]
          end
        end
      end
    end
  end
end
