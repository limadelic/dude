module Dude
  class Minion
    def self.limits(...) = Limits.new(...)

    class Limits
      DEFAULT = 5

      def initialize(timeout)
        @timeout = timeout || {}
      end

      def of(name, dom)
        return [dudes[name], name] if dudes.key?(name)
        return [doms[dom], "dom #{dom}"] if doms.key?(dom)

        [@timeout.fetch('default', DEFAULT), 'default']
      end

      def with(kind, name, minutes)
        case kind
        when :dude then @timeout.merge('dudes' => dudes.merge(name => minutes))
        when :dom then @timeout.merge('doms' => doms.merge(name => minutes))
        when :default then @timeout.merge('default' => minutes)
        end
      end

      def without(kind, name)
        case kind
        when :dude then @timeout.merge('dudes' => dudes.except(name))
        when :dom then @timeout.merge('doms' => doms.except(name))
        when :default then @timeout.except('default')
        end
      end

      def renamed(old, new)
        return @timeout unless dudes.key?(old)

        @timeout.merge('dudes' => dudes.except(old).merge(new => dudes[old]))
      end

      private

      def dudes = @timeout.fetch('dudes', {})

      def doms = @timeout.fetch('doms', {})
    end
  end
end
