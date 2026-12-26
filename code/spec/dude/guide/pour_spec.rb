require 'socket'
require 'dude/guide/pour'

RSpec.describe Dude::Guide::Pour do
  let(:pour) { Class.new { include Dude::Guide::Pour; public :leave }.new }
  let(:run) { Struct.new(:stopped) { def stop = self.stopped = true }.new }

  it 'ends the run when a reader sends many packets and closes' do
    left, right = UNIXSocket.pair
    sender = Thread.new do
      50_000.times { right.write('x') }
      right.close
    end
    pour.leave(run, left)
    sender.join
    expect(run.stopped).to be true
  ensure
    [left, right].each { _1&.close }
  end
end
