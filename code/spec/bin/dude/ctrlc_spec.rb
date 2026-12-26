require 'pty'
require 'timeout'
require 'tmpdir'
require 'fileutils'
require 'rbconfig'
require_relative '../../spec_helper'

describe 'Ctrl-C while dude waits for claude' do
  let(:bin) { File.expand_path('../../../bin/dude', __dir__) }
  let(:home) { Dir.mktmpdir('ctrlc_home') }
  let(:folder) { Dir.mktmpdir('ctrlc_folder') }
  let(:fake) { Dir.mktmpdir('ctrlc_claude') }
  let(:calls) { File.join(fake, 'calls') }
  let(:slow) { File.join(fake, 'slow') }
  let(:started) { File.join(fake, 'started') }
  let(:job) { File.join(fake, 'job') }
  let(:stdin_seen) { File.join(fake, 'stdin') }
  let(:roster) { File.join(home, '.claude', 'dude', 'roster.json') }
  let(:stand_in) do
    [
      "#!#{RbConfig.ruby}",
      "File.open(#{calls.inspect}, 'a') { _1.puts ARGV.join(' ') }",
      "File.write(#{stdin_seen.inspect}, $stdin.tty? ? 'tty' : $stdin.read)",
      "slow_path = #{slow.inspect}",
      "job_path = #{job.inspect}",
      "slowed = File.exist?(slow_path) && File.read(slow_path) == ARGV.first",
      "if ARGV.first == 'agents'",
      "  File.write(#{started.inspect}, '') if slowed",
      "  sleep 3 if slowed",
      "  json = '[{\"id\":\"job1\",\"name\":\"walter\"}]'",
      "  puts File.exist?(job_path) ? json : '[]'",
      '  exit 0',
      'end',
      "File.write(#{started.inspect}, '') if slowed",
      "sleep 3 if slowed",
      "File.write(#{job.inspect}, '')",
      "File.open(#{calls.inspect}, 'a') { _1.puts 'bg-end' }",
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

  let(:cd_shell) { 'cd "$0" && exec "$@"' }

  after { [home, folder, fake].each { FileUtils.rm_rf(_1) } }

  def bundler_off
    ENV.keys.grep(/\A(BUNDLE|RUBYOPT|RUBYLIB)/).to_h { [_1, nil] }
  end

  def start(*args)
    File.write(File.join(fake, 'claude'), stand_in)
    File.chmod(0o755, File.join(fake, 'claude'))
    PTY.spawn(env, 'sh', '-c', cd_shell, folder, RbConfig.ruby, bin, *args)
  end

  def drain(reader)
    text = +''
    loop { text << reader.readpartial(4096) }
  rescue EOFError, Errno::EIO
    text
  end

  def wait_started
    Timeout.timeout(10) { sleep 0.05 until File.exist?(started) }
  end

  def start_slow(kind, *args)
    File.write(slow, kind)
    reader, _writer, pid = start(*args)
    wait_started
    [reader, pid]
  end

  def interrupt(kind, target, *args)
    reader, pid = start_slow(kind, *args)
    Process.kill('INT', target == :group ? -pid : pid)
    [Timeout.timeout(20) { drain(reader) }, Process.wait2(pid).last]
  ensure
    Process.kill('KILL', -pid) rescue nil
  end

  def calls_text = File.exist?(calls) ? File.read(calls) : ''

  def roster_text = File.exist?(roster) ? File.read(roster) : ''

  describe 'ls with INT in the agents call' do
    let!(:result) { interrupt('agents', :pid, 'ls') }

    it 'prints no Ruby line and exits 130' do
      expect(result.first).not_to match(/\.rb:\d+/)
      expect(result.last.exitstatus).to eq(130)
    end
  end

  describe 'new with INT in the first agents call' do
    let!(:result) { interrupt('agents', :pid, 'new', 'walter') }

    it 'prints no Ruby line, exits 130 and leaves nothing' do
      expect(result.first).not_to match(/\.rb:\d+/)
      expect(result.last.exitstatus).to eq(130)
      expect(roster_text).not_to include('walter')
      expect(Dir.glob(File.join(home, '**', '*walter*'))).to be_empty
    end
  end

  %i[pid group].each do |target|
    describe "new with INT to the #{target} in the slow --bg start" do
      let!(:result) { interrupt('--bg', target, 'new', 'walter') }

      it 'prints only failed: interrupted and exits 1' do
        expect(result.first.strip).to eq('failed: interrupted')
        expect(result.last.exitstatus).to eq(1)
      end

      it 'leaves no roster row' do
        expect(roster_text).not_to include('walter')
      end
    end
  end

  describe 'the stdin of claude' do
    let!(:result) do
      reader, writer, pid = start('ls')
      writer.write("typed\n")
      drain(reader)
      Process.wait(pid)
    end

    it 'is not the terminal of dude' do
      expect(File.read(stdin_seen)).to eq('')
    end
  end

  describe 'the wait for the slow start' do
    let!(:result) { interrupt('--bg', :pid, 'new', 'walter') }

    it 'ends the start before the stop and rm' do
      lines = calls_text.lines.map(&:strip)
      expect(lines.index('bg-end')).to be < lines.index('stop job1')
    end
  end
end
