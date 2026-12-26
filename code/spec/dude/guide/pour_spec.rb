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

  it 'ends the run when a reader resets the connection' do
    door = TCPServer.new('127.0.0.1', 0)
    reader = TCPSocket.new('127.0.0.1', door.addr[1])
    left = door.accept
    reader.setsockopt(Socket::SOL_SOCKET, Socket::SO_LINGER, [1, 0].pack('ii'))
    reader.close
    pour.leave(run, left)
    expect(run.stopped).to be true
  ensure
    [door, left].each { _1&.close }
  end

  it 'raises nothing when a leave and a close come at once' do
    left, right = UNIXSocket.pair
    right.close
    counted = Struct.new(:stops) { def stop = self.stops += 1; def code = 0 }
    run = counted.new(0)
    pour = Class.new { include Dude::Guide::Pour; public :leave, :close }.new
    pour.instance_variable_set(:@run, run)
    pour.instance_variable_set(:@gate, Mutex.new)
    threads = [
      Thread.new { pour.leave(run, left) },
      Thread.new { pour.close(run) }
    ]
    expect { threads.each(&:join) }.not_to raise_error
    expect(run.stops).to be_between(1, 2)
  ensure
    [left, right].each { _1&.close }
  end
end
