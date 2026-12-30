module Dude
  module Interface
    class Hooks
      class Line
        def initialize(bin, hook)
          @bin = bin
          @hook = hook
        end

        def place(groups)
          line = line_from(groups)
          home = groups.find { @hook.covers?(_1) && holds?(_1) }
          list = groups.filter_map { |g| settle(g, (line if g.equal?(home))) }
          home ? list : list + [group(line)]
        end

        def clear(groups) = groups.filter_map { |g| sweep(g, nil) }

        private

        def line_from(groups)
          slow = groups.select { holds?(_1) }.flat_map { _1['hooks'] }
            .find { ours?(_1) && _1['timeout'] }
          { 'command' => "#{@bin} #{@hook.word}", **slow.to_h.slice('timeout') }
        end

        def settle(group, line) = holds?(group) ? sweep(group, line) : group

        def sweep(group, line)
          return group unless mine?(group)

          entries =
            line ? aim(group, line) : group['hooks'].reject { ours?(_1) }
          entries.empty? ? nil : group.merge('hooks' => entries)
        end

        def aim(group, line)
          first = group['hooks'].index { ours?(_1) }
          group['hooks'].each_with_index.filter_map do |e, i|
            next e unless ours?(e)

            e.merge(line) if i == first
          end
        end

        def holds?(group) = @hook.reaches?(group) && mine?(group)

        def mine?(group) = Array(group['hooks']).any? { ours?(_1) }

        def ours?(entry) = @hook.ours?(entry)

        def group(line)
          entry = { 'type' => 'command', **line }
          { 'matcher' => @hook.matcher, 'hooks' => [entry] }.compact
        end
      end
    end
  end
end
