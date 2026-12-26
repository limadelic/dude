require_relative '../lib/ship'
require 'fileutils'

describe Ship do
  let(:sha) { 'abc123' }
  let(:host) { 'host' }
  let(:builds) { File.join(Dir.mktmpdir('ship'), 'builds.txt') }
  let(:calls) { [] }
  let(:runs) { '[{"databaseId":1}]' }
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

  context 'when CI is red or has no run' do
    let(:runs) { '[]' }

    it 'stops before any build' do
      expect { ship.call }.to raise_error(SystemExit)
        .and output(/#{sha} has no green CI/).to_stderr
      expect(calls.map(&:first)).to eq(%w[git gh])
    end
  end

  context 'when the copy fails' do
    let(:broken) { 'scp' }

    it 'exits with no line in the builds file' do
      expect { ship.call }.to raise_error(SystemExit)
        .and output(/scp failed/).to_stderr
      expect(File.exist?(builds)).to be false
    end
  end

  context 'when the install fails' do
    let(:broken) { 'install' }

    it 'exits with no line in the builds file' do
      expect { ship.call }.to raise_error(SystemExit)
        .and output(/gem install failed/).to_stderr
      expect(File.exist?(builds)).to be false
    end
  end
end
