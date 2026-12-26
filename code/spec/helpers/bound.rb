require 'timeout'

module Bound
  def within(seconds, &) = Timeout.timeout(seconds, &)

  def end_run(run) = within(5) { run&.stop }
end
