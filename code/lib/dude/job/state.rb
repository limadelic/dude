require 'json'

module Dude
  module Job
    module State
      def self.read(path, files: File) = JSON.parse(files.read(path))
    end
  end
end
