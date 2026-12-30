module Dude
  module Usage
    module Log
      class SessionId
        def call(path)
          if path.include?('/subagents/')
            parent_id(path)
          else
            own_id(path)
          end
        end

        private

        def parent_id(path)
          parts = path.split('/')
          parts[parts.rindex('subagents') - 1]
        end

        def own_id(path)
          File.basename(path, '.jsonl')
        end
      end
    end
  end
end
