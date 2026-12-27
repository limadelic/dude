module ForkCaller
  def self.start = Process.fork { nil }
end
