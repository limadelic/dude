require_relative '../../files'

module Dude
  module Dudes
    module Moves
      module Bak
        def self.aside(path)
          return unless Files.exist?(path)

          free(path).tap { |bak| Files.mv(path, bak) }
        end

        def self.free(path)
          return "#{path}.bak" unless Files.exist?("#{path}.bak")

          (2..).lazy.map { |n| "#{path}.bak#{n}" }.find { !Files.exist?(_1) }
        end
      end
    end
  end
end
