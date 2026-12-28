require 'json'
require_relative '../files'

module Dude
  module Job
    module State
      def self.read(path, files: Files) = JSON.parse(files.read(path))
    end
  end
end
