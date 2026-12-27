require_relative 'wiring'
require_relative 'line'

module Dude
  class Hooks
    class Groups
      include Wiring

      def initialize(bin)
        @bin = bin
      end

      def place(data)
        HOOKS.reduce(drop(data, OLD_MINION)) do |acc, h|
          edit(acc, h) { _1.place(_2) }
        end
      end

      def clear(data) = edit(drop_all(data), RECAP) { _1.clear(_2) }

      private

      def drop_all(data) = (HOOKS + [OLD_MINION]).reduce(data) { drop(_1, _2) }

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
