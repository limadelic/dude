require 'json'

module Dude
  module Helpers
    module Json
      def read_json(path)
        JSON.load_file(path) rescue nil
      end
    end
  end
end
