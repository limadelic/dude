require_relative '../lib/ship'
require 'fileutils'

describe Ship do
  let(:sha) { 'abc123' }
  let(:host) { 'host' }
  let(:builds) { File.join(Dir.mktmpdir('ship'), 'builds.txt') }
  let(:calls) { [] }
  let(:runs) { '[{"status":"completed","conclusion":"success"}]' }
  let(:folders) { [] }
  let(:broken) { nil }

  before do
    allow(Open3).to receive(:capture2e) do |*args, **_|
      calls << args
      answer(args)
    end
  end

  def ship = Ship.new(sha, host, builds)

  def answer(args)
    return git(args) if args.first == 'git'
    return unpack(args) if args.first == 'tar'
    return remote(args.last) if args.first == 'ssh'

    reply(args.first == 'gh' ? runs : '', !bad?(args.join(' ')))
  end

  def git(args)
    return reply('/repo') if args.include?('--show-toplevel')
    return reply('') if args.include?('archive')

    reply("#{sha}\n")
  end

  def unpack(args)
    folders << args[3]
    dir = File.join(args[3], 'code')
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, 'duder.gemspec'), gemspec)
    reply('')
  end

  def gemspec = "Gem::Specification.new do |s|\n  s.version = '0.2.6'\nend\n"

  def remote(line)
    text = line.include?('metadata') ? sha : '0.2.6.1'
    reply(text, !bad?(line))
  end

  def bad?(text) = broken && text.include?(broken)

  def reply(text, good = true)
    [text, double('status', success?: good, exitstatus: good ? 0 : 1)]
  end

  it 'builds, copies, installs and records a green sha' do
    expect { ship.call }.to output(/0\.2\.6\.1 is on host/).to_stdout
    expect(calls.map(&:first)).to include('gem', 'scp')
    expect(calls.map(&:last).grep(/install/)).not_to be_empty
    expect(File.read(builds)).to eq("1 #{sha}\n")
  end

  it 'asks gh for the newest push run of the sha' do
    expect { ship.call }.to output.to_stdout
    gh = calls.find { |args| args.first == 'gh' }
    expect(gh).to include('--commit', sha, '--event', 'push', '--limit', '1')
  end

  it 'removes the build folder after a good run' do
    expect { ship.call }.to output.to_stdout
    expect(folders).not_to be_empty
    expect(folders.map { |dir| File.exist?(dir) }).to all(be false)
  end

  shared_examples 'stops before any build' do
    it 'stops before any build' do
      expect { ship.call }
        .to raise_error(SystemExit)
        .and output(/#{sha} has no green CI/).to_stderr
      expect(calls.map(&:first)).to eq(%w[git gh])
    end
  end

  context 'when CI has no run' do
    let(:runs) { '[]' }

    include_examples 'stops before any build'
  end

  context 'when the newest run failed' do
    let(:runs) { '[{"status":"completed","conclusion":"failure"}]' }

    include_examples 'stops before any build'
  end

  context 'when the newest run is still running' do
    let(:runs) { '[{"status":"in_progress","conclusion":""}]' }

    include_examples 'stops before any build'
  end

  context 'when the copy fails' do
    let(:broken) { 'scp' }

    it 'exits with no line in the builds file' do
      expect { ship.call }
        .to raise_error(SystemExit)
        .and output(/scp failed/).to_stderr
      expect(File.exist?(builds)).to be false
    end

    it 'removes the build folder' do
      expect { ship.call }.to raise_error(SystemExit).and output.to_stderr
      expect(folders.map { |dir| File.exist?(dir) }).to all(be false)
    end
  end

  context 'when the proof fails' do
    let(:broken) { 'help' }

    it 'exits 1 with no line in the builds file' do
      expect { ship.call }
        .to raise_error(SystemExit) { |e| expect(e.status).to eq 1 }
        .and output(/dude help failed/).to_stderr
      expect(File.exist?(builds)).to be false
    end
  end

  context 'when the install fails' do
    let(:broken) { 'install' }

    it 'exits with no line in the builds file' do
      expect { ship.call }
        .to raise_error(SystemExit)
        .and output(/gem install failed/).to_stderr
      expect(File.exist?(builds)).to be false
    end
  end
end
