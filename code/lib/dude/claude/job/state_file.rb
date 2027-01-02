require 'json'
require_relative '../../env'
require_relative '../../files'
require_relative '../../local/recap/lock'

module Dude
  module Claude
    module Job
      class StateFile
        Lock = Local::Recap::Lock

        def self.path(id, claude = Env.claude)
          "#{claude}/jobs/#{id}/state.json"
        end

        def self.paths(claude = Env.claude)
          Files.glob(path('*', claude))
        end

        def initialize(path, lock: Lock)
          @path = path
          @lock = lock
        end

        def merge(changes)
          rewrite { |json| json.merge(changes) }
        end

        def remove(key)
          rewrite { |json| json.reject { |name, _| name == key } }
        end

        private

        def rewrite(&change)
          @lock.new(@lock.key(@path)).call { edit(&change) }
        end

        def edit
          text = Files.read(@path)
          json = JSON.parse(text)
          updated = yield(json)
          store(text, updated) unless updated == json
        end

        def store(text, json)
          Files.write("#{@path}.bak", text)
          Files.write(@path, dump(text, json))
        end

        def dump(text, json)
          pretty = text.chomp.include?("\n")
          body = pretty ? JSON.pretty_generate(json) : JSON.generate(json)
          text.end_with?("\n") ? "#{body}\n" : body
        end
      end
    end
  end
end
