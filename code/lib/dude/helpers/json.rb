require 'json'
require_relative '../files'

module Dude
  module Helpers
    def self.json = Json

    module Json
      def read_json(path)
        text = Files.text(path, encoding: Encoding::UTF_8)
        JSON.parse(text) if text
      rescue StandardError
        nil
      end
    end
  end
end
