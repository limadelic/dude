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

        def put(name, value = nil, &block)
          @file.hold { store(name, value, &block) }
        end

        private

        def store(name, value, &block)
          record = current
          value = block.call(record[name]) if block
          after = replaced(record, name, value)
          return if after == record

          after.empty? ? delete : @file.write(after)
        end

        def replaced(record, name, value)
          gone = value.nil? || value.empty?
          gone ? record.except(name) : record.merge(name => value)
        end

        def current = @file.read || {}

        def delete
          Files.delete(@path) if Files.exist?(@path)
        end
      end
    end
  end
end
