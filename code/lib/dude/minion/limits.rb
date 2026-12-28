module Dude
  class Minion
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

      private

      def dudes = @timeout.fetch('dudes', {})

      def doms = @timeout.fetch('doms', {})
    end
  end
end
