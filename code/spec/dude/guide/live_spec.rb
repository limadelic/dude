require 'fileutils'
require 'open3'
require 'rbconfig'
require 'timeout'
require 'dude/guide/live'
require_relative '../../helpers/gone'
require_relative '../../helpers/bound'

RSpec.describe Dude::Guide::Live do
  include_context 'made-up home'
  include Gone
  include Bound

  around do |example|
    ENV['DUDE_GUIDE'] = 'parent'
    example.run
  ensure
    ENV.delete('DUDE_GUIDE')
  end

  let(:env_script) { 'puts "guide=#{ENV.fetch("DUDE_GUIDE", "none")}"' }

  it 'does not give the child DUDE_GUIDE, even when the guide has it' do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', env_script])
    live = described_class.new([24, 80])
    out = +''
    within(10) do
      out << (live.read || break) until out.match?(/guide=\S+\r?\n/)
    end

    expect(out).to include 'guide=none'
  ensure
    end_run(live)
  end

  describe 'the keychain flag of the child' do
    around do |example|
      saved = ENV['KEYCHAIN_UNLOCKED']
      ENV['KEYCHAIN_UNLOCKED'] = nil
      example.run
    ensure
      ENV['KEYCHAIN_UNLOCKED'] = saved
    end

    it 'gives the child KEYCHAIN_UNLOCKED and no DUDE_GUIDE' do
      script = 'puts "guide=#{ENV.fetch("DUDE_GUIDE", "none")} ' \
               'keychain=#{ENV.fetch("KEYCHAIN_UNLOCKED", "none")}"'
      stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
      live = described_class.new([24, 80])
      out = +''
      within(10) do
        out << (live.read || break) until out.match?(/keychain=\S+\r?\n/)
      end

      expect(out).to include 'guide=none keychain=true'
    ensure
      end_run(live)
    end
  end

  describe 'a yolo start over ssh' do
    let(:home) { ENV.fetch('HOME') }
    let(:fake) { File.join(home, 'bin') }
    let(:mark) { File.join(home, 'security.mark') }
    let(:cleared) { ENV.keys.grep(/\A(BUNDLE|RUBYOPT|RUBYLIB)/) }

    around do |example|
      keys = %w[SSH_CONNECTION PATH KEYCHAIN_UNLOCKED] + cleared
      saved = keys.to_h { [_1, ENV[_1]] }
      cleared.each { ENV[_1] = nil }
      ENV['KEYCHAIN_UNLOCKED'] = nil
      ENV['SSH_CONNECTION'] = '1'
      ENV['PATH'] = "#{fake}:#{saved['PATH']}"
      example.run
    ensure
      saved&.each { |key, value| ENV[key] = value }
    end

    before do
      FileUtils.mkdir_p(fake)
      fake_tool('security', "touch #{mark}\nexit 1")
      fake_tool('claude', 'exit 1')
    end

    def fake_tool(name, body)
      path = File.join(fake, name)
      File.write(path, "#!/bin/sh\n#{body}\n")
      File.chmod(0o755, path)
    end

    it 'never calls security in the child of Live' do
      live = described_class.new([24, 80])
      within(10) { live.code }

      expect(File.exist?(mark)).to be false
    ensure
      end_run(live)
    end

    it 'calls security without KEYCHAIN_UNLOCKED, so the mark is proved' do
      env = { 'KEYCHAIN_UNLOCKED' => nil }
      Open3.capture2e(env, *Dude::Guide::Run::DUDE, 'yolo')

      expect(File.exist?(mark)).to be true
    end
  end

  it 'lets the timer end quiet when stop closes the pty first' do
    threads = []
    allow(Thread).to receive(:new).and_wrap_original do |make, &block|
      make.call(&block).tap { threads << _1 }
    end
    stub_const('Dude::Guide::Run::DUDE', ['sleep', '60'])
    live = described_class.new([24, 80])
    ours = threads.dup
    live.instance_variable_get(:@keys).close
    expect { within(5) { ours.each(&:join) } }.not_to raise_error
  ensure
    end_run(live)
  end

  it 'lets a second call come while a type waits for room' do
    stub_const('Dude::Guide::Run::DUDE', ['sleep', '60'])
    live = described_class.new([24, 80])
    keys = live.instance_variable_get(:@keys)
    allow(keys).to receive(:write_nonblock).and_return(:wait_writable)
    allow(keys).to receive(:wait_writable) { sleep 0.5; true }
    typing = Thread.new { live.type('a') rescue nil }
    sleep 0.2
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    live.resize([30, 100])
    expect(Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).to be < 1
    within(10) { typing.join }
  ensure
    end_run(live)
  end

  it 'stop comes back while a type waits for room in a mute program' do
    stub_const('Dude::Guide::Run::DUDE', ['sleep', '60'])
    live = described_class.new([24, 80])
    pid = live.instance_variable_get(:@pid)
    keys = live.instance_variable_get(:@keys)
    allow(keys).to receive(:write_nonblock).and_return(:wait_writable)
    typing = Thread.new { live.type('a' * 65_536) rescue $! }
    sleep 0.5
    within(5) { live.stop }
    expect(within(5) { typing.value }).to be_a Dude::Guide::Reject
    expect(gone?(pid)).to be true
  ensure
    end_run(live)
  end

  it 'closes the pty of a command that ended before its start' do
    stub_const('Dude::Guide::Run::DUDE', ['sleep', '60'])
    stub_const('Dude::Guide::Live::HOLD', 'exit 3')
    live = described_class.new([24, 80])
    expect(live.instance_variable_get(:@screen)).to be_closed
  ensure
    end_run(live)
  end

  it 'gives the end code of a program that ended, and refuses after' do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', 'exit 3'])
    live = described_class.new([24, 80])
    expect(within(5) { live.code }).to eq 3
    expect { live.type('a') }.to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
    expect { live.resize([30, 100]) }.to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
  ensure
    end_run(live)
  end
end
