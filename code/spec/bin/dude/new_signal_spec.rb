require 'pty'
require 'open3'
require 'timeout'
require 'tmpdir'
require 'fileutils'
require 'rbconfig'
require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/birth/creation'
require_relative '../../../lib/dude/dudes/hush'

describe 'dude new ended by a signal' do
  let(:bin) { File.expand_path('../../../bin/dude', __dir__) }
  let(:home) { Dir.mktmpdir('new_home') }
  let(:folder) { Dir.mktmpdir('new_folder') }
  let(:fake) { Dir.mktmpdir('new_claude') }
  let(:roster) { File.join(home, '.claude', 'dude', 'roster.json') }
  let(:calls) { File.join(fake, 'calls') }
  let(:started) { File.join(fake, 'started') }
  let(:hold) { File.join(fake, 'hold') }
  let(:job) { File.join(fake, 'job') }
  let(:stuck) { File.join(fake, 'stuck') }
  let(:stand_in) do
    [
      "#!#{RbConfig.ruby}",
      "File.open(#{calls.inspect}, 'a') { _1.puts ARGV.join(' ') }",
      "if ARGV.first == 'agents'",
      "  Process.kill('HUP', Process.ppid) if File.exist?(#{hold.inspect})",
      "  sleep 30 if File.exist?(#{stuck.inspect})",
      "  listed = File.exist?(#{job.inspect})",
      "  listed &&= File.exist?(#{started.inspect})",
      "  puts listed ? '[{\"id\":\"job1\",\"name\":\"walter\"}]' : '[]'",
      '  exit 0',
      'end',
      'if $stdin.tty?',
      "  File.write(#{started.inspect}, '')",
      "  print 'Trust this folder? (y/n) '",
      '  $stdin.gets',
      '  exit 1',
      'end',
      'puts "Workspace not trusted. Run claude once, then retry."',
      'exit 1'
    ].join("\n") + "\n"
  end
  let(:env) do
    {
      'HOME' => home,
      'PATH' => "#{fake}:/usr/bin:/bin",
      'CLAUDE_CODE_SESSION_ID' => nil,
      'GEM_HOME' => ENV.fetch('GEM_HOME', nil),
      'GEM_PATH' => ENV.fetch('GEM_PATH', nil)
    }.merge(bundler_off)
  end

  after { [home, folder, fake].each { FileUtils.rm_rf(_1) } }

  def bundler_off
    ENV.keys.grep(/\A(BUNDLE|RUBYOPT|RUBYLIB)/).to_h { [_1, nil] }
  end

  SHELL = 'cd "$0" && exec "$@"'

  def command = [RbConfig.ruby, bin, 'new', 'walter']

  def start
    File.write(File.join(fake, 'claude'), stand_in)
    File.chmod(0o755, File.join(fake, 'claude'))
    PTY.spawn(env, 'sh', '-c', SHELL, folder, *command)
  end

  def screen_until(reader, text)
    screen = +''
    Timeout.timeout(10) do
      screen << reader.readpartial(4096) until screen.include?(text)
    end
    screen
  end

  def drain(reader)
    text = +''
    loop { text << reader.readpartial(4096) }
  rescue EOFError, Errno::EIO
    text
  end

  def finish(reader, pid)
    text = Timeout.timeout(5) { drain(reader) }
    [text, wait_for(pid)]
  ensure
    kill_group(pid)
  end

  def kill_group(pid)
    Process.kill('KILL', -pid)
  rescue Errno::ESRCH, Errno::EPERM
    nil
  end

  def wait_for(pid)
    Timeout.timeout(10) { Process.wait2(pid).last }
  rescue Timeout::Error
    Process.kill('KILL', pid)
    raise
  end

  def end_at(signal)
    reader, _writer, pid = start
    screen_until(reader, 'Trust this folder?')
    Process.kill(signal, pid)
    finish(reader, pid)
  end

  def end_in_group(file)
    reader, _writer, pid = start
    screen_until(reader, 'Trust this folder?')
    File.write(file, '')
    Process.kill('HUP', -pid)
    finish(reader, pid).last
  end

  def roster_text = File.exist?(roster) ? File.read(roster) : ''

  def calls_text = File.exist?(calls) ? File.read(calls) : ''

  def homes
    [home, folder].flat_map do |root|
      Dir.glob(File.join(root, '**', '*walter*'), File::FNM_DOTMATCH)
    end
  end

  def again
    out, = Open3.capture2e(env, *command, chdir: folder)
    out
  end

  %w[HUP TERM INT].each do |signal|
    describe signal do
      let!(:text_and_status) { end_at(signal) }
      let(:text) { text_and_status.first }
      let(:status) { text_and_status.last }

      it 'ends by itself with no trace' do
        expect(status.exitstatus).not_to eq(0)
        expect(text).not_to match(/SignalException|\.rb:\d+/)
      end

      it 'says it was interrupted' do
        expect(text).to include('failed: interrupted')
      end

      it 'leaves no roster row and no home' do
        expect(roster_text).not_to include('walter')
        expect(homes).to be_empty
      end

      it 'lets the next dude new get to the trust line' do
        expect(again)
          .to include('Workspace not trusted. Run claude once, then retry.')
      end
    end
  end

  describe 'a second HUP while undo runs' do
    let!(:status) { end_in_group(hold) }

    it 'ends failed and leaves no roster row and no home' do
      expect(status.exitstatus).to eq(1)
      expect(roster_text).not_to include('walter')
      expect(homes).to be_empty
    end
  end

  describe 'ended by a hangup' do
    def end_by_hangup
      reader, writer, pid = start
      screen_until(reader, 'Trust this folder?')
      [reader, writer].each(&:close)
      Process.kill('HUP', -pid)
      wait_or_kill(pid)
    end

    def wait_or_kill(pid)
      Timeout.timeout(2) { Process.wait2(pid) }
    rescue Timeout::Error
      Process.kill('KILL', -pid)
      raise
    end

    before { end_by_hangup }

    it 'ends in under 2 seconds with no roster row and no home' do
      expect(roster_text).not_to include('walter')
      expect(homes).to be_empty
    end
  end

  describe 'an agents call that hangs during undo' do
    def end_hung
      reader, _writer, pid = start
      screen_until(reader, 'Trust this folder?')
      File.write(stuck, agent_calls.to_s)
      hup_and_wait(pid)
    end

    def hup_and_wait(pid)
      Process.kill('HUP', -pid)
      Timeout.timeout(10) { sleep 0.05 until agent_calls > noted }
    ensure
      Process.kill('KILL', -pid)
      Process.wait(pid)
    end

    def noted = File.read(stuck).to_i

    def agent_calls = calls_text.scan(/^agents/).size

    before { end_hung }

    it 'still leaves no roster row and no home' do
      expect(roster_text).not_to include('walter')
      expect(homes).to be_empty
    end
  end

  describe 'a job the false claude made' do
    let!(:status) { end_in_group(job) }

    it 'is stopped and removed in the undo' do
      expect(calls_text).to include('stop job1', 'rm job1')
    end
  end

  describe 'undo order' do
    let(:made) { Dude::Dudes::Birth::Creation.new('walter', nil, nil, nil) }
    let(:home_double) { double('home') }
    let(:roster_double) { double('roster', drop: nil) }
    let(:steps) { [] }

    before do
      allow(Dude::Dudes::Roster).to receive(:new).and_return(roster_double)
      allow(roster_double).to receive(:drop) { steps << :row }
      allow(made).to receive(:home).and_return(home_double)
      allow(home_double).to receive(:discard) { steps << :home }
      allow(made).to receive(:drop_jobs) { steps << :jobs }
    end

    it 'runs home and jobs after a roster error' do
      allow(roster_double).to receive(:drop).and_raise(IOError, 'row')
      expect { Dude::Dudes::Hush.run { made.send(:undo) } }
        .to raise_error(IOError, 'row')
      expect(steps).to eq(%i[home jobs])
    end

    it 'stops the job after a home error' do
      allow(home_double).to receive(:discard).and_raise(Errno::EACCES)
      expect { Dude::Dudes::Hush.run { made.send(:undo) } }
        .to raise_error(Errno::EACCES)
      expect(steps).to eq(%i[row jobs])
    end

    it 'keeps the first error when a later step raises too' do
      allow(roster_double).to receive(:drop).and_raise(IOError, 'first')
      allow(made).to receive(:drop_jobs).and_raise(IOError, 'second')
      expect { Dude::Dudes::Hush.run { made.send(:undo) } }
        .to raise_error(IOError, 'first')
    end
  end

  describe 'a signal in the first undo step after a refused make' do
    let(:made) { Dude::Dudes::Birth::Creation.new('walter', nil, nil, nil) }
    let(:steps) { [] }

    before do
      allow(made).to receive(:removed?).and_return(false)
      allow(made).to receive(:choice)
        .and_return(double('choice', taken?: false, twin: nil))
      allow(made).to receive(:make).and_raise(StandardError, 'refused')
      allow(made).to receive(:drop_row) do
        steps << :row
        Process.kill('TERM', Process.pid)
      end
      allow(made).to receive(:drop_home) { steps << :home }
      allow(made).to receive(:drop_jobs) { steps << :jobs }
    end

    it 'runs all three undo steps and says the first error' do
      expect { made.call }.to output("failed: refused\n").to_stdout
        .and raise_error(SystemExit)
      expect(steps).to eq(%i[row home jobs])
    end
  end

  describe Dude::Dudes::Hush do
    let(:mark) { proc {} }

    before { trap('TERM', mark) }
    after { trap('TERM', 'DEFAULT') }

    it 'gives back the old handler after success' do
      Dude::Dudes::Hush.run {}
      expect(trap('TERM', 'DEFAULT')).to eq(mark)
    end

    it 'gives back the old handler after an error' do
      expect { Dude::Dudes::Hush.run { raise 'x' } }.to raise_error('x')
      expect(trap('TERM', 'DEFAULT')).to eq(mark)
    end

    it 'raises once and does nothing for a second signal' do
      seen = []
      result = Dude::Dudes::Hush.run do
        begin
          Process.kill('TERM', Process.pid)
        rescue SignalException => e
          seen << e.class
          Process.kill('TERM', Process.pid)
        end
        :done
      end
      expect(seen).to eq([SignalException])
      expect(result).to eq(:done)
    end

    it 'raises Interrupt for INT' do
      expect { Dude::Dudes::Hush.run { Process.kill('INT', Process.pid) } }
        .to raise_error(Interrupt)
    end

    it 'keeps an ignored signal ignored' do
      was = trap('HUP', 'IGNORE')
      Dude::Dudes::Hush.run { Process.kill('HUP', Process.pid) }
      expect(trap('HUP', was)).to eq('IGNORE')
    end
  end
end
