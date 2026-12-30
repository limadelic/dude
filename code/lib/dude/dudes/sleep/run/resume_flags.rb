require_relative '../../birth/start'
require_relative '../../../env'
require_relative '../../../files'
require_relative 'skip_flag'
require_relative '../../roster/reader'

module Dude
  module Dudes
    module Sleep
      module Run
        module ResumeFlags
          Start = Birth::Start
          FILES = Birth::Start::FILES
          SkipFlag = Run::SkipFlag
          Reader = Dudes::Roster::Reader

          def self.flags(name, registry, session,
            skip: SkipFlag.new(session))
            settings(name, registry) + skip.call
          end

          def self.settings(name, registry)
            home, files = home_of(name, registry)
            files = existing(home, files)
            return [] if files.empty?

            ['--settings', Start.settings(home, files)]
          end

          def self.home_of(name, registry)
            row = registry.known_rows.fetch(name, {})
            return [row['home'], FILES] unless row['parent']

            [fork_home(row) || parent_home(registry, row), ['CLAUDE.md']]
          end

          def self.fork_home(row)
            return unless row['id']

            folder = File.join(Env.forks, row['id'])
            folder if Files.exist?(folder)
          end

          def self.parent_home(registry, row)
            registry.known_rows.dig(row['parent'], 'home')
          end

          def self.existing(home, files)
            return [] unless home

            files.select { |file| Files.file?(File.join(home, file)) }
          end

          def self.loaded
            Reader.new.tap(&:load)
          end
        end
      end
    end
  end
end
