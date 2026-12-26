require_relative '../spec_helper'
require 'json'
require 'stringio'
require 'tmpdir'
require_relative '../../lib/dude/transcript/dude_registry'
require_relative '../../lib/dude/helpers/new_command'
require_relative '../../lib/dude/loops/agents'

def roster_path(dir) = File.join(dir, 'roster.json')

def roster_for(dir, silos)
  doms = { 'plum' => { 'path' => dir } }
  File.write(roster_path(dir), JSON.generate('silos' => silos, 'doms' => doms))
  File.read(roster_path(dir))
end

def catch_exit
  yield
  [0, '']
rescue SystemExit => e
  [e.status, e.message]
end

def capture
  original, $stdout = $stdout, StringIO.new
  status, message = catch_exit { yield }
  [$stdout.string, status, message]
ensure
  $stdout = original
end

def fork_into(dir, words)
  Dude::Transcript::DudeRegistry.path = roster_path(dir)
  registry = Dude::Transcript::DudeRegistry.new(roster_path(dir)).tap(&:load)
  capture { Dude::Helpers::NewCommand.new(words, registry).call }
ensure
  Dude::Transcript::DudeRegistry.path = nil
end

def run_fork_case(silos, words)
  Dir.mktmpdir('forkofgone') do |dir|
    before = roster_for(dir, silos)
    out, status, message = fork_into(dir, words)
    [out, message, status, before, File.read(roster_path(dir))]
  end
end

def expect_refused(result, name)
  out, err, status, before, after = result
  expect(out).to eq ''
  expect(err).to eq "failed: #{name} is a fork"
  expect(status).to eq 1
  expect(after).to eq before
end

def at_words(target) = ['@', target, 'new', 'fork', 'feat']

GONE_OAK = { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' }
GONE_FORK = {
  'id' => 'g1', 'parent' => 'oak', 'fork' => 'gone', 'dom' => 'plum',
  'removed' => true
}
LIVE_FORK = {
  'id' => 'l1', 'parent' => 'oak', 'fork' => 'live', 'dom' => 'plum'
}

BIN = File.expand_path('../../bin/dude', __dir__)

def gone_roster(home) = File.join(home, '.claude', 'dude', 'roster.json')

DEFAULT_SILOS = { 'oak' => GONE_OAK, 'oak ⑂ gone' => GONE_FORK }

def seed_home(home, silos = DEFAULT_SILOS)
  FileUtils.mkdir_p(File.dirname(gone_roster(home)))
  doms = { 'plum' => { 'path' => home } }
  File.write(gone_roster(home), JSON.generate('silos' => silos, 'doms' => doms))
end

def fake_claude(fake)
  log = File.join(fake, 'calls.log')
  path = File.join(fake, 'claude')
  File.write(path, "#!/bin/sh\necho \"$*\" >> '#{log}'\necho '[]'\n")
  File.chmod(0o755, path)
  log
end

def bin_env(home, fake)
  off = ENV.keys.grep(/\A(BUNDLE|RUBYOPT|RUBYLIB)/).to_h { [_1, nil] }
  { 'HOME' => home, 'PATH' => "#{fake}:/usr/bin:/bin" }.merge(off)
end

def sandbox(home, fake, words, silos)
  seed_home(home, silos)
  log = fake_claude(fake)
  out, err, status = Open3.capture3(
    bin_env(home, fake), RbConfig.ruby, BIN, *words, chdir: home
  )
  [out, err, status.exitstatus, File.read(gone_roster(home)), File.read(log)]
end

def bin_run(*words, silos: DEFAULT_SILOS)
  Dir.mktmpdir('gonehome') do |home|
    Dir.mktmpdir('gonefake') { |fake| sandbox(home, fake, words, silos) }
  end
end

describe 'fork of a removed fork' do
  before do
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { [] }
  end

  it 'refuses with the failed line, exit 1, roster unchanged' do
    silos = { 'oak' => GONE_OAK, 'oak ⑂ gone' => GONE_FORK }
    expect_refused(run_fork_case(silos, at_words('oak ⑂ gone')), 'oak ⑂ gone')
  end

  it 'refuses the same when oak is removed too' do
    removed_oak = GONE_OAK.merge('removed' => true)
    silos = { 'oak' => removed_oak, 'oak ⑂ gone' => GONE_FORK }
    expect_refused(run_fork_case(silos, at_words('oak ⑂ gone')), 'oak ⑂ gone')
  end

  it 'refuses a live fork by full name before the listing' do
    silos = { 'oak' => GONE_OAK, 'oak ⑂ live' => LIVE_FORK }
    expect_refused(run_fork_case(silos, at_words('oak ⑂ live')), 'oak ⑂ live')
  end

  it 'refuses a removed fork named by suffix' do
    silos = { 'oak' => GONE_OAK, 'oak ⑂ gone' => GONE_FORK }
    words = ['fork', 'gone', 'new', 'fork', 'feat']
    expect_refused(run_fork_case(silos, words), 'oak ⑂ gone')
  end

  it 'refuses a live fork named by suffix' do
    silos = { 'oak' => GONE_OAK, 'oak ⑂ live' => LIVE_FORK }
    words = ['fork', 'live', 'new', 'fork', 'feat']
    expect_refused(run_fork_case(silos, words), 'oak ⑂ live')
  end

  it 'refuses through bin/dude before any listing, no claude' do
    words = ['oak ⑂ gone', 'new', 'fork', 'feat']
    out, err, status, roster, calls = bin_run(*words)
    expect(out).to eq ''
    expect(err).to eq "failed: oak ⑂ gone is a fork\n"
    expect(status).to eq 1
    expect(JSON.parse(roster)['silos'].keys).to eq ['oak', 'oak ⑂ gone']
    expect(calls.lines.grep_v(/\Aagents /)).to eq []
  end

  it 'forks a dude that has a removed fork' do
    out, err, status, roster, _calls = bin_run('oak', 'new', 'fork', 'feat')
    expect(out).to include("made: oak ⑂ feat\n")
    expect(err).to eq ''
    expect(status).to eq 0
    expect(JSON.parse(roster)['silos'].keys).to include('oak ⑂ feat')
  end

  it 'does not refuse a dom set for its removed fork' do
    _out, err, _status, _roster, _calls = bin_run(
      'dom', 'plum', 'new', 'fork', 'feat'
    )
    expect(err).not_to include('is a fork')
  end

  it 'does not refuse a type set with a fork in it' do
    _out, err, _status, _roster, _calls = bin_run('core', 'new', 'fork', 'feat')
    expect(err).not_to include('is a fork')
  end

  it 'refuses a forks set that reaches a live fork, on stderr' do
    silos = { 'oak' => GONE_OAK, 'oak ⑂ live' => LIVE_FORK }
    _out, err, status, _roster, _calls = bin_run(
      'forks', 'new', 'fork', 'feat', silos: silos
    )
    expect(err).to eq "failed: oak ⑂ live is a fork\n"
    expect(status).to eq 1
  end

  it 'does not refuse a glob set with a fork in it' do
    out, err, _status, _roster, _calls = bin_run('oak*', 'new', 'fork', 'feat')
    expect(err).not_to include('is a fork')
    expect(out).not_to eq ''
  end
end
