require_relative '../spec_helper'
require 'open3'
require 'pty'

SPAWN_WAYS = {
  'Process.spawn claude' => -> { Process.spawn('claude') },
  'Process.spawn full path' => -> { Process.spawn('/nowhere/claude') },
  'Process.spawn env hash' => -> { Process.spawn({ 'A' => '1' }, 'security') },
  'Process.spawn argv' => -> { Process.spawn(['claude', 'claude']) },
  'Process.spawn shell' => -> { Process.spawn('cd / && claude agents') },
  'Kernel spawn' => -> { spawn('claude') },
  'Kernel system' => -> { system('claude') },
  'Kernel system shell' => -> { system('cd / && claude agents') },
  'Kernel exec full path' => -> { exec('/nowhere/claude') },
  'backticks' => -> { `claude agents` },
  'percent x' => -> { %x(claude agents) },
  'Kernel fork' => -> { fork { exit! } },
  'Process.fork' => -> { Process.fork { exit! } },
  'IO.popen' => -> { IO.popen('claude') { nil } },
  'Open3.capture2' => -> { Open3.capture2('claude') },
  'Open3.capture2e' => -> { Open3.capture2e('claude') },
  'Open3.capture3' => -> { Open3.capture3('claude') },
  'Open3.popen2' => -> { Open3.popen2('claude') { nil } },
  'Open3.popen2e' => -> { Open3.popen2e('claude') { nil } },
  'Open3.popen3' => -> { Open3.popen3('claude') { nil } },
  'Open3.pipeline' => -> { Open3.pipeline(%w[claude agents]) },
  'PTY.spawn' => -> { PTY.spawn('claude') { nil } },
  'transcript scan' => -> { Process.spawn('/no/dude', 'transcript', 'scan') }
}.freeze

describe SpawnGuard do
  SPAWN_WAYS.each do |name, call|
    it "refuses #{name}" do
      expect { call.call }.to raise_error(SpawnGuardError)
    end
  end

  describe 'a fork by caller path' do
    def forking?(path) = SpawnGuard.forking_user?(path)

    it('lets the timer fork') { expect(forking?('pomo/timer.rb')).to be true }
    it('lets launcher fork') { expect(forking?('pomo/launcher.rb')).to be true }
    it('refuses another file') { expect(forking?('pomo/state.rb')).to be false }
  end

  describe 'a harmless spawn' do
    let(:pid) { Process.spawn('true', out: File::NULL, err: File::NULL) }

    after { Process.wait(pid) }

    it 'lets it through with options' do
      expect(pid).to be_positive
    end
  end
end
