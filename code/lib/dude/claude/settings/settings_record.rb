require_relative '../../env'
require_relative '../../files'
require_relative 'settings_file'

module Dude
  module Claude
    module Settings
      class SettingsRecord
        def initialize(
          path = File.join(Env.claude, 'dude', 'settings.json')
        )
          @path = path
          @file = SettingsFile.new(path)
        end

        def part(name) = current[name]

        def put(name, value)
          record = current
          gone = value.nil? || value.empty?
          after = gone ? record.except(name) : record.merge(name => value)
          return if after == record

          after.empty? ? delete : @file.write(after)
        end

        private

        def current = @file.read || {}

        def delete
          Files.delete(@path) if Files.exist?(@path)
        end
      end
    end
  end
end
