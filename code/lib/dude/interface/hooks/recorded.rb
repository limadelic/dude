require_relative 'line'
require_relative 'wiring'
require_relative 'lines'

module Dude
  module Interface
    class Hooks
      class Recorded
        OLD_MINION = Wiring::OLD_MINION

        def initialize(lines)
          @lines = lines
        end

        def strip(settings)
          hooks = settings['hooks']
          return settings unless hooks.is_a?(Hash)

          events = hooks.filter_map { |event, groups| keep(event, groups) }.to_h
          return settings if events == hooks

          with_hooks(settings, events)
        end

        private

        def with_hooks(settings, events)
          return settings.except('hooks') if events.empty?

          settings.merge('hooks' => events)
        end

        def keep(event, groups)
          return [event, groups] unless groups.is_a?(Array)

          left = groups.filter_map { |group| strip_group(event, group) }
          return [event, groups] if left == groups

          [event, left] unless left.empty?
        end

        def strip_group(event, group)
          all = Array(group['hooks'])
          kept = all.reject { |entry| recorded?(event, group, entry) }
          return group if kept.size == all.size

          group.merge('hooks' => kept) unless kept.empty?
        end

        def recorded?(event, group, entry)
          writer_shape?(group, entry) &&
            (@lines.include?(Lines.line_of(event, group, entry)) ||
              old_minion?(event, group, entry))
        end

        def old_minion?(event, group, entry)
          hook = OLD_MINION
          event == hook.event && group['matcher'] == hook.matcher &&
            hook.ours?(entry)
        end

        def writer_shape?(group, entry)
          entry == { 'type' => 'command', 'command' => entry['command'] } &&
            (group.keys - %w[matcher hooks]).empty?
        end
      end
    end
  end
end
