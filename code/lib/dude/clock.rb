require 'date'
require 'timeout'

module Dude
  def self.clock = Clock

  module Clock
    def self.now = Time.now
    def self.today = Date.today
    def self.pause(secs) = Kernel.sleep(secs)
    def self.timeout(secs, &) = Timeout.timeout(secs, &)
  end
end
