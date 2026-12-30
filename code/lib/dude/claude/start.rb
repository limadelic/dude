require_relative 'trust'
require_relative 'call'
require_relative 'failure/failed'

module Dude
  module Claude
    class Start
      Failed = Failure::Failed
      YOLO = 'run `dude yolo` first'

      def initialize(call = Call.new, trust = Trust)
        @call = call
        @trust = trust
      end

      def run(*arguments, chdir: '.')
        @call.run(*arguments, chdir: chdir)
      rescue Failed => e
        raise Failed, YOLO if disclaimed?(e)
        raise unless refused?(e) && @trust.terminal?

        @trust.new(arguments, chdir, e.message).call
      end

      private

      def disclaimed?(error) = error.all.include?('accepting the disclaimer')

      def refused?(error) = error.all.include?('not trusted')
    end
  end
end
