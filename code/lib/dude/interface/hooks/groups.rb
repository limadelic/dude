require_relative 'wiring'
require_relative 'line'

module Dude
  module Interface
    class Hooks
      class Groups
        include Wiring

        def initialize(bin)
          @bin = bin
        end

        def place(data) = edit_all(data) { _1.place(_2) }

        def clear(data) = edit_all(data) { _1.clear(_2) }

        private

        def edit_all(data, &)
          HOOKS.reduce(drop(data, OLD_MINION)) { |acc, h| edit(acc, h, &) }
        end

        def edit(data, hook)
          list = groups(data, hook.event)
          kept = yield Line.new(@bin, hook), list
          kept == list ? data : put(data, hook, kept)
        end

        def drop(data, hook)
          all = groups(data, hook.event)
          kept = all.filter_map { |g| strip(g, hook) }
          kept == all ? data : put(data, hook, kept)
        end

        def strip(group, hook)
          return group unless group['matcher'] == hook.matcher
          return group unless Array(group['hooks']).any? { hook.ours?(_1) }

          entries = group['hooks'].reject { |e| hook.ours?(e) }
          entries.empty? ? nil : group.merge('hooks' => entries)
        end

        def put(data, hook, list)
          all = (data['hooks'] || {}).merge(hook.event => list)
          all.delete(hook.event) if list.empty?
          all.empty? ? data.except('hooks') : data.merge('hooks' => all)
        end

        def groups(data, event) = (data['hooks'] || {})[event] || []
      end
    end
  end
end
