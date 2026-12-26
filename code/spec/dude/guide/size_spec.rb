require 'rbconfig'
require 'timeout'
require 'tmpdir'
require 'dude/guide/live'
require_relative '../../helpers/gone'
require_relative '../../helpers/bound'

RSpec.describe Dude::Guide::Live do
  include_context 'made-up home'
  include Gone
  include Bound

  around { |example| Dir.mktmpdir('size') { |dir| @dir = dir; example.run } }

  let(:mark) { File.join(@dir, 'mark') }
  let(:lives) { [] }
  let(:script) do
    <<~'RUBY'
      require 'io/console'
      tty = IO.console
      show = -> { $stdout.syswrite("size=#{tty.winsize}\n") }
      trap('WINCH') { show.call }
      File.write(ARGV.first, 'ran')
      show.call
      $stdin.raw do
        loop do
          text = $stdin.readpartial(1024).unpack1('H*')
          $stdout.syswrite("keys=#{text}\n")
        end
      end
    RUBY
  end

  before do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script, mark])
  end

  after { lives.each { end_run(_1) } }

  def start(size = [24, 148])
    Dude::Guide::Live.new(size).tap { lives << _1 }
  end

  def until_text(live, text)
    out = +''
    within(5) { out << live.read until out.include?(text) }
    out
  end

  it 'has the true size before the first instruction, ten times' do
    10.times do
      live = start
      live.resize([46, 140])
      out = until_text(live, 'size=[46, 140]')
      expect(out[/size=\[[^\]]*\]/]).to eq 'size=[46, 140]'
      within(5) { live.stop }
      lives.clear
    end
  end

  it 'starts with the guess when no size comes in time' do
    stub_const('Dude::Guide::Live::LIMIT', 0.2)
    expect(until_text(start, 'size=[24, 148]')).to include 'size=[24, 148]'
  end

  it 'waits for a slow child to stop itself while the timer is short' do
    stub_const('Dude::Guide::Live::HOLD', 'sleep 0.5; kill -STOP $$; exec "$@"')
    stub_const('Dude::Guide::Live::LIMIT', 0.2)
    expect(until_text(start, 'size=[24, 148]')).to include 'size=[24, 148]'
  end

  it 'sees a later resize' do
    stub_const('Dude::Guide::Live::LIMIT', 0.2)
    live = start
    until_text(live, 'size=[24, 148]')
    live.resize([30, 100])
    expect(until_text(live, 'size=[30, 100]')).to include 'size=[30, 100]'
  end

  it 'delivers keys written before the start' do
    stub_const('Dude::Guide::Live::LIMIT', 0.2)
    live = start
    live.type('ab')
    expect(until_text(live, 'keys=6162')).to include 'keys=6162'
  end

  it 'is an ended run when the command ends before its start' do
    stub_const('Dude::Guide::Live::HOLD', 'exit 3')
    live = start
    expect(within(5) { live.code }).to eq 3
    expect(File.exist?(mark)).to be false
  end

  it 'refuses a type and a resize after the end with 410' do
    stub_const('Dude::Guide::Live::HOLD', 'exit 3')
    live = start
    within(5) { live.code }
    expect { live.type('a') }.to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
    expect { live.resize([30, 100]) }.to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
  end

  it 'sends no signal after the child is reaped' do
    stub_const('Dude::Guide::Live::HOLD', 'exit 3')
    live = start
    expect(Process).not_to receive(:kill)
    within(5) { live.stop }
  end

  it 'stops two times without harm' do
    stub_const('Dude::Guide::Live::LIMIT', 0.2)
    live = start
    within(5) { live.stop }
    expect { within(5) { live.stop } }.not_to raise_error
  end

  it 'refuses a child that never stops itself, and reaps it' do
    stub_const('Dude::Guide::Live::HOLD', 'sleep 60')
    stub_const('Dude::Guide::Live::SETTLE', 0.2)
    pids = []
    allow(PTY).to receive(:spawn).and_wrap_original do |original, *args, **opts|
      original.call(*args, **opts).tap { pids << _1.last }
    end
    expect { start }.to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 503 }
    expect { Process.waitpid(pids.first, Process::WNOHANG) }.to raise_error(Errno::ECHILD)
  ensure
    if pids.first && !zombie_or_gone?(pids.first)
      Process.kill('KILL', -pids.first)
    end
  end

  it 'ends and reaps the child when the size cannot be set, and raises again' do
    stub_const('Dude::Guide::Live::HOLD', 'kill -STOP $$; sleep 60')
    stub_const('Dude::Guide::Live::LIMIT', 0.2)
    allow_any_instance_of(IO).to receive(:winsize=).and_raise(Errno::EIO)
    pids = []
    ios = []
    allow(PTY).to receive(:spawn).and_wrap_original do |original, *args, **opts|
      original.call(*args, **opts).tap do |screen, _, pid|
        pids << pid
        ios << screen
      end
    end
    expect { start }.to raise_error(Errno::EIO)
    expect { Process.waitpid(pids.first, Process::WNOHANG) }.to raise_error(Errno::ECHILD)
    expect(ios.first).to be_closed
  ensure
    if pids.first && !zombie_or_gone?(pids.first)
      Process.kill('KILL', -pids.first)
    end
  end

  it 'never runs a command stopped before its start' do
    stub_const('Dude::Guide::Live::LIMIT', 0.2)
    timers = []
    allow(Thread).to receive(:new).and_wrap_original do |make, &block|
      make.call(&block).tap { timers << _1 }
    end
    live = start
    ours = timers.dup
    pid = live.instance_variable_get(:@pid)
    within(5) { live.stop }
    within(5) { ours.each(&:join) }
    expect(File.exist?(mark)).to be false
    expect(gone?(pid)).to be true
  end
end
