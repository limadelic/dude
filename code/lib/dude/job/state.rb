require 'json'
require_relative '../files'

module Dude
  module Job
    def self.state = State

    module State
      def self.read(path) = JSON.parse(Files.read(path))
    end
  end
end
