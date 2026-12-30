require 'json'
require_relative '../../files'

module Dude
  module Claude
    module Job
      module State
        def self.read(path) = JSON.parse(Files.read(path))
      end
    end
  end
end
