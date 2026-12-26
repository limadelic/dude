module Dude
  class Hooks
    class Recap
      def initialize(bin, hook)
        @bin = bin
        @hook = hook
      end

      def place(groups)
        home = groups.index { |g| g['matcher'].nil? && bare?(g) }
        list = groups.each_with_index.filter_map do |g, i|
          sweep(g, i == home)
        end
        home ? list : list + [group]
      end

      def clear(groups)
        groups.filter_map { |g| sweep(g, false) }
      end

      private

      def sweep(group, keep)
        return group unless bare?(group)

        entries = keep ? aim(group) : group['hooks'].reject { ours?(_1) }
        entries.empty? ? nil : group.merge('hooks' => entries)
      end

      def aim(group)
        first = group['hooks'].index { ours?(_1) }
        group['hooks'].each_with_index.filter_map do |e, i|
          next e unless ours?(e)

          e.merge('command' => command) if i == first
        end
      end

      def bare?(group) = Array(group['hooks']).any? { ours?(_1) }

      def ours?(entry) = Hooks.ours?(entry, @hook)

      def command = "#{@bin} #{@hook.word}"

      def group = { 'hooks' => [{ 'type' => 'command', 'command' => command }] }
    end
  end
end
