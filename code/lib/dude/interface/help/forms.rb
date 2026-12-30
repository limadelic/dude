require 'json'
require_relative '../../files'

module Dude
  module Interface
    module Help
      class Forms
        PATH = File.join(__dir__, 'forms.json')

        def self.lines(word, usage, text)
          rows = table.fetch(word, [])
          pad = [usage, *rows.map(&:first)].map(&:size).max
          [
            "dude #{usage.ljust(pad)}  # #{text}",
            *rows.map { |form, desc| "dude #{form.ljust(pad)}  # #{desc}" }
          ]
        end

        def self.table = JSON.parse(Files.read(PATH))
      end
    end
  end
end
