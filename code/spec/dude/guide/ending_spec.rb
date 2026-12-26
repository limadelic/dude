require 'timeout'
require 'dude/guide/prompt'

RSpec.describe 'a run and the line after it' do
  include_context 'made-up home'

  around { |example| Timeout.timeout(5) { example.run } }

  let(:prompt) { Dude::Guide::Prompt.new }
  let(:gate) { Queue.new }
  let(:stopping) { Queue.new }
  let(:started) { Queue.new }
  let(:runs) { Queue.new }
  let(:marks) { Queue.new }
  let(:hold) { Queue.new }
  let(:help) { { 'line' => 'dude help', 'rows' => '24', 'cols' => '80' } }
  let(:late) { { 'line' => 'dude yolo', 'rows' => '24', 'cols' => '80' } }
  let(:asks) { { 'line' => 'dude new walter', 'rows' => '24', 'cols' => '80' } }
  let(:busy) { Dude::Guide::Prompt::BUSY }
  let(:pipe) { IO.pipe }
  let(:later) { IO.pipe }
  let(:idle_pipe) { IO.pipe }

  let(:out) do
    Class.new do
      def initialize(marks, hold)
        @marks = marks
        @hold = hold
      end

      def <<(text)
        @marks << text
        @hold.pop if text.start_with?("\e")
        self
      end
    end
  end

  let(:reply) do
    Class.new do
      def initialize(sink) = @sink = sink
      def stream(_ = {}) = yield(@sink)
    end.new(out.new(marks, hold))
  end

  let(:run_class) do
    Class.new do
      attr_reader :screen

      def id = nil

      def initialize(stopping, gate)
        @stopping = stopping
        @gate = gate
        @screen, @pen = IO.pipe
      end

      def done = @pen.close

      def read
        @screen.readpartial(4096)
      rescue EOFError
        nil
      end

      def code = 3

      def stop
        @stopping << :stop
        @gate.pop
        @screen.close
      end
    end
  end

  before do
    allow(Dude::Guide::Run).to receive(:new) { start }
  end

  after do
    gate.close
    hold.close
    [pipe, later, idle_pipe].each { |ends| ends.each(&:close) }
  end

  def start
    started << :run
    run = run_class.new(stopping, gate)
    runs << run
    run
  end

  def line(form, io)
    Thread.new { attempt(form, io) }
  end

  def attempt(form, io)
    prompt.call(form, io, reply)
    :ok
  rescue Dude::Guide::Reject => e
    e
  end

  def finished(thread, limit = 2)
    raise "still running after #{limit} s" unless thread.join(limit)

    thread.value
  end

  def idle = idle_pipe.first

  it 'gives 428 to a line once the run before has ended' do
    allow_any_instance_of(Dude::Guide::NewDude).to receive(:question)
      .and_return("This makes walter. y/n\n")
    reader, writer = pipe
    first = line(help, reader)
    Timeout.timeout(2) { started.pop }
    writer.close
    Timeout.timeout(2) { stopping.pop }
    second = line(asks, idle)
    expect(second.join(0.2)).to be_nil
    gate << :go
    expect(finished(second).status).to eq 428
    expect(finished(first)).to eq :ok
  end

  it 'gives 409 at once to a line while a run is going' do
    reader, writer = pipe
    first = line(help, reader)
    Timeout.timeout(2) { started.pop }
    second = finished(line(late, idle))
    expect([second.status, second.message]).to eq [409, busy]
    writer.close
    Timeout.timeout(2) { stopping.pop }
    gate << :go
    expect(finished(first)).to eq :ok
  end

  it 'gives 409 when the run before does not end in time' do
    stub_const('Dude::Guide::Prompt::WAIT', 0.2)
    reader, writer = pipe
    first = line(help, reader)
    Timeout.timeout(2) { started.pop }
    writer.close
    Timeout.timeout(2) { stopping.pop }
    second = finished(line(late, idle))
    expect([second.status, second.message]).to eq [409, busy]
    gate << :go
    expect(finished(first)).to eq :ok
  end

  it 'sends the end code, and takes a line at once after the mark' do
    2.times { gate << :go }
    first = line(help, idle)
    Timeout.timeout(2) { started.pop }
    runs.pop.done
    mark = Timeout.timeout(2) { marks.pop }
    expect(mark).to eq "\e]777;exit=3\a"
    second = line(help, later.first)
    Timeout.timeout(2) { started.pop }
    2.times { hold << :go }
    runs.pop.done
    expect(finished(first)).to eq :ok
    expect(finished(second)).to eq :ok
  end

  it 'gives a failed run with its text when the program cannot start' do
    2.times { gate << :go }
    2.times { hold << :go }
    allow(Dude::Guide::Run).to receive(:new).and_raise(Errno::ENOENT, 'dude')
    prompt.call(help, pipe.first, reply)
    expect(marks.pop).to eq 'No such file or directory - dude'
    expect(marks.pop).to eq "\e]777;exit=1\a"
    allow(Dude::Guide::Run).to receive(:new) { start }
    thread = line(help, later.first)
    Timeout.timeout(2) { started.pop }
    runs.pop.done
    expect(finished(thread)).to eq :ok
  end

  it 'passes a line only through Consent, as a list of words' do
    consent = Dude::Guide::Consent.new
    expect(consent.words('dude help', nil)).to eq ['help']
    expect(status_of { consent.words('dude help; ls', nil) }).to eq 422
  end

  def status_of
    yield
  rescue Dude::Guide::Reject => e
    e.status
  end
end
