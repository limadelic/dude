require 'json'
require_relative '../files'

module Dude
  module StatusLine
    module StatusFile
      def self.load(dir)
        Files.json(path(dir)) || {}
      rescue StandardError
        {}
      end

      def self.save(dir, status)
        Files.replace(path(dir), JSON.generate(status))
      end

      def self.home
        File.join(Dir.home, '.claude')
      end

      def self.path(dir)
        File.join(dir, 'status.json')
      end
    end
  end
end
