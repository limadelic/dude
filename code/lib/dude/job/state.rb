require 'json'

module Dude
  module Job
    module State
      def self.read(path) = JSON.load_file(path)
    end
  end
end
