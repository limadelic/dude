require 'fileutils'

module Dude
  module Dudes
    module Moves
      module Bak
        def self.aside(path)
          return unless File.exist?(path)

          free(path).tap { |bak| FileUtils.mv(path, bak) }
        end

        def self.free(path)
          return "#{path}.bak" unless File.exist?("#{path}.bak")

          (2..).lazy.map { |n| "#{path}.bak#{n}" }.find { !File.exist?(_1) }
        end
      end
    end
  end
end
