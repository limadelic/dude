require 'date'

module Dude
  module Clock
    def self.now = Time.now
    def self.today = Date.today
    def self.pause(secs) = Kernel.sleep(secs)
  end
end
