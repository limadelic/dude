require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'

describe 'bin/dude mv of a session with no id in the roster' do
  let(:bin) { File.expand_path('../../bin/dude', __dir__) }
  let(:home) { Dir.mktmpdir('mv_home') }
  let(:fake) { Dir.mktmpdir('mv_claude') }
  let(:env) do
    {
      'HOME' => home,
      'LC_ALL' => 'en_US.UTF-8',
      'PATH' => "#{fake}:#{File.dirname(RbConfig.ruby)}:/usr/bin:/bin"
    }.merge(bundler_off)
  end
  let(:oak) { '5e7c0a10-0300-4000-8000-000000000300' }
  let(:feat) { '5e7c0a10-0301-4000-8000-000000000301' }
  let(:finch) { '5e7c0a10-0302-4000-8000-000000000302' }
  let(:wren) { '5e7c0a10-0303-4000-8000-000000000303' }
  let(:wren2) { '7a1b2c30-0304-4000-8000-000000000304' }

  def bundler_off
    ENV.keys.grep(/\A(BUNDLE|RUBYOPT|RUBYLIB)/).to_h { [_1, nil] }
  end

  def dude(*args)
    Open3.capture3(env, RbConfig.ruby, bin, *args)
  end

  def session(name, id, pid = nil)
    row = { name:, sessionId: id, state: 'idle' }
    row[:pid] = pid if pid
    store(row, id)
    touch(id)
  end

  def store(row, id)
    dir = File.join(home, '.claude', 'sessions')
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, "#{id}.json"), JSON.generate(row))
  end

  def touch(id)
    dir = File.join(home, '.claude', 'projects', 'fixture')
    FileUtils.mkdir_p(dir)
    FileUtils.touch(File.join(dir, "#{id}.jsonl"))
  end

  def job(id, name)
    dir = File.join(home, '.claude', 'jobs', id[0, 8])
    FileUtils.mkdir_p(dir)
    state = { name:, sessionId: id, state: 'idle', respawnFlags: [] }
    File.write(File.join(dir, 'state.json'), JSON.generate(state))
  end

  def job_name(id)
    path = File.join(home, '.claude', 'jobs', id[0, 8], 'state.json')
    JSON.parse(File.read(path))['name']
  end

  def roster(silos)
    dir = File.join(home, '.claude', 'dude')
    FileUtils.mkdir_p(dir)
    data = { silos:, doms: {} }
    File.write(File.join(dir, 'roster.json'), JSON.pretty_generate(data))
  end

  def fake_claude
    path = File.join(fake, 'claude')
    FileUtils.cp(File.expand_path('../fixtures/mv_claude', __dir__), path)
    File.chmod(0o755, path)
  end

  before { fake_claude }

  it 'renames a live fork with no id, and back' do
    session('oak', oak, 4001)
    session('oak ⑂ feat', feat, 4002)
    roster('oak' => {}, 'oak ⑂ feat' => { 'fork' => 'oak' })

    expect(dude('oak', 'mv', 'elm')[2].exitstatus).to eq(0)
    listing = dude('ls').first
    expect(listing).to include('elm ⑂ feat')
    expect(listing).not_to include('oak ⑂ feat')

    back = dude('elm', 'mv', 'oak')
    expect(back[1]).not_to include('is there already')
    expect(dude('ls').first).to include('oak ⑂ feat')
  end

  it 'brings back a stopped dude with no id under its new name' do
    session('finch', finch)
    roster('finch' => { 'home' => File.join(home, 'finch') })
    FileUtils.mkdir_p(File.join(home, 'finch'))

    expect(dude('finch', 'mv', 'heron').first).to eq("finch is heron now\n")
    expect(dude('on', 'heron').first).to eq("on: heron\n")
  end

  it 'gives the name to the session that was stopped last' do
    store({ name: 'wren', sessionId: wren, state: 'stopped' }, wren)
    touch(wren)
    roster('wren' => { 'id' => wren })
    row = { name: 'wren', sessionId: wren2, state: 'idle', pid: 4004 }
    store(row.merge(id: wren2[0, 8]), wren2)
    touch(wren2)
    job(wren, 'wren')
    job(wren2, 'wren')

    expect(dude('wren', 'off')[2].exitstatus).to eq(0)
    expect(dude('wren', 'mv', 'moss')[2].exitstatus).to eq(0)
    expect(job_name(wren2)).to eq('moss')
    expect(job_name(wren)).to eq('wren')
  end

  it 'leaves the roster as it was after a mv there and back' do
    session('wren', wren, 4003)
    roster('wren' => { 'id' => wren })
    path = File.join(home, '.claude', 'dude', 'roster.json')
    before = File.binread(path)

    dude('wren', 'mv', 'moss')
    dude('moss', 'mv', 'wren')

    expect(File.binread(path)).to eq(before)
  end
end
