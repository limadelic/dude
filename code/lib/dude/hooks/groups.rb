require_relative 'wiring'
require_relative 'recap'

module Dude
  class Hooks
    class Groups
      include Wiring

      def initialize(bin)
        @bin = bin
      end

      def place(data) = place_all(drop(data, OLD_MINION))

      def clear(data) = recap(drop_all(data)) { _1.clear(_2) }

      private

      def place_all(data)
        HOOKS.reduce(data) do |acc, h|
          h == RECAP ? recap(acc) { _1.place(_2) } : place_hook(acc, h)
        end
      end

      def drop_all(data) = (HOOKS + [OLD_MINION]).reduce(data) { drop(_1, _2) }

      def recap(data)
        list = groups(data, RECAP.event)
        kept = yield Recap.new(@bin, RECAP), list
        kept == list ? data : put(data, RECAP, kept)
      end

      def place_hook(data, hook)
        list = groups(data, hook.event)
        aimed = list.map { aim(_1, hook) }
        return put(data, hook, aimed) if present?(data, hook)

        put(data, hook, list + [group(hook)])
      end

      def present?(data, hook)
        groups(data, hook.event).any? { covers?(_1, hook) && live?(_1, hook) }
      end

      def covers?(group, hook)
        words = group['matcher'].to_s.split('|')
        words.empty? || words.include?('*') || (hook.needs - words).empty?
      end

      def live?(group, hook)
        same = group['matcher'] == hook.matcher
        Array(group['hooks']).any? do |e|
          hook.ours?(e) && (same || e['command'] == "#{@bin} #{hook.word}")
        end
      end

      def aim(group, hook)
        return group unless group['matcher'] == hook.matcher && group['hooks']

        entries = group['hooks'].map do |e|
          hook.ours?(e) ? e.merge('command' => "#{@bin} #{hook.word}") : e
        end
        group.merge('hooks' => entries)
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

      def group(hook)
        command = { 'type' => 'command', 'command' => "#{@bin} #{hook.word}" }
        { 'matcher' => hook.matcher, 'hooks' => [command] }.compact
      end

      def groups(data, event) = (data['hooks'] || {})[event] || []
    end
  end
end
