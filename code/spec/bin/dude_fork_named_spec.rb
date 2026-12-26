require_relative '../spec_helper'
require 'fileutils'
require 'json'
require 'open3'
require 'tmpdir'

describe 'bin/dude fork of a named fork' do
  def gone_oak = { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' }

  def gone_fork
    {
      'id' => 'g1', 'parent' => 'oak', 'fork' => 'gone', 'dom' => 'plum',
      'removed' => true
    }
  end

  def live_fork
    { 'id' => 'l1', 'parent' => 'oak', 'fork' => 'live', 'dom' => 'plum' }
  end

  def bin = File.expand_path('../../bin/dude', __dir__)

  def gone_roster(home) = File.join(home, '.claude', 'dude', 'roster.json')

  def default_silos = { 'oak' => gone_oak, 'oak ⑂ gone' => gone_fork }

  def seed_home(home, silos)
    FileUtils.mkdir_p(File.dirname(gone_roster(home)))
    doms = { 'plum' => { 'path' => home, 'label' => File.join(home, 'plum') } }
    json = JSON.generate('silos' => silos, 'doms' => doms)
    File.write(gone_roster(home), json)
    seed_transcripts(home, silos)
  end

  def seed_transcripts(home, silos)
    dir = File.join(home, '.claude', 'projects', 'plum')
    FileUtils.mkdir_p(dir)
    silos.each_value do |row|
      File.write(File.join(dir, "#{row['id']}.jsonl"), '')
    end
  end

  def fake_claude(home, fake)
    log = File.join(fake, 'calls.log')
    path = File.join(fake, 'claude')
    File.write(path, fake_script(home, log))
    File.chmod(0o755, path)
    log
  end

  def fake_script(home, log)
    "#!/bin/sh\necho \"$*\" >> '#{log}'\n" \
      "if [ \"$1\" = --bg ]; then #{bg_steps(home)}; else echo '[]'; fi\n"
  end

  def bg_steps(home)
    jobs = File.join(home, '.claude', 'jobs', 'abc1')
    projects = File.join(home, '.claude', 'projects', 'plum')
    [
      "mkdir -p '#{jobs}' '#{projects}'",
      "echo '{\"sessionId\":\"s9\"}' > '#{jobs}/state.json'",
      "touch '#{projects}/s9.jsonl'",
      'echo backgrounded abc1'
    ].join('; ')
  end

  def bin_env(home, fake)
    off = ENV.keys.grep(/\A(BUNDLE|RUBYOPT|RUBYLIB)/).to_h { [_1, nil] }
    { 'HOME' => home, 'PATH' => "#{fake}:/usr/bin:/bin" }.merge(off)
  end

  def sandbox(home, fake, words, silos)
    seed_home(home, silos)
    log = fake_claude(home, fake)
    out, err, status = Open3.capture3(
      bin_env(home, fake), RbConfig.ruby, bin, *words, chdir: home
    )
    [out, err, status.exitstatus, File.read(gone_roster(home)), File.read(log)]
  end

  def bin_run(*words, silos: default_silos)
    Dir.mktmpdir('gonehome') do |home|
      Dir.mktmpdir('gonefake') { |fake| sandbox(home, fake, words, silos) }
    end
  end

  it 'refuses through bin/dude, only the list of agents is read' do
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
    silos = { 'oak' => gone_oak, 'oak ⑂ live' => live_fork }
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
