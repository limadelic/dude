require 'json'
require_relative '../../files'
require_relative '../../local/recap/lock'
require_relative 'swap'

module Dude
  module Claude
    module Settings
      class SettingsFile
        Lock = Local::Recap::Lock
        MODE = 0o644

        def self.broken = '~/.claude/settings.json is not valid JSON, ' \
          'repair it and type the command again'.freeze

        def initialize(path, swap: Swap.new, lock: Lock)
          @path = path
          @swap = swap
          @lock = lock
        end

        def hold(&block)
          @lock.new(@lock.key(@path)).call(&block)
        end

        def read
          data = Files.data(text)
          data if data.is_a?(Hash)
        end

        def write(data)
          path = target
          @swap.write(path, "#{JSON.pretty_generate(data)}\n", mode_of(path))
        end

        def writable? = Files.writable?(@path)

        private

        def text
          body = Files.exist?(@path) ? Files.read(@path) : ''
          body.strip.empty? ? '{}' : body
        end

        def target
          Files.exist?(@path) ? Files.realpath(@path) : @path
        end

        def mode_of(path)
          Files.exist?(path) ? Files.stat(path).mode & 0o7777 : MODE
        end
      end
    end
  end
end
