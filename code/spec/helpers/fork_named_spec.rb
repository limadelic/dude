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
end
