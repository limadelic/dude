module Dude
  module Launch
    module ExitCode
      def self.of(status)
        status.signaled? ? 128 + status.termsig : status.exitstatus
      end
    end
  end
end
