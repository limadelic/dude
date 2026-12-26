require 'rbconfig'
require 'timeout'
require 'dude/guide/run'

RSpec.describe Dude::Guide::Run do
  include_context 'made-up home'

  around do |example|
    ENV['CLAUDE_CODE_SESSION_ID'] = 'outside'
    example.run
  ensure
    ENV.delete('CLAUDE_CODE_SESSION_ID')
  end

  let(:script) do
    <<~'RUBY'
      puts "session=#{ENV.key?('CLAUDE_CODE_SESSION_ID')}"
    RUBY
  end

  let(:kill_script) do
    ['sh', '-c', 'trap "" HUP; sleep 60 & echo $$ $!; wait']
  end

  let(:background) { ['sh', '-c', 'trap "" HUP; sleep 60 & echo $!'] }

  def gone?(pid)
    Timeout.timeout(5) { sleep 0.05 until gone_now?(pid) }
    true
  rescue Timeout::Error
    false
  end

  def gone_now?(pid)
    stat = `ps -o stat= -p #{pid}`.strip
    stat.empty? || stat.start_with?('Z')
  end

  def read_until(run, pattern)
    out = +''
    Timeout.timeout(5) { out << (run.read || break) until out.match?(pattern) }
    out
  end

  it 'does not give the child the claude session id' do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
    run = described_class.new(['x'], [24, 80])
    out = +''
    Timeout.timeout(5) { loop { out << (run.read || break) } }
    run.code
    expect(out).to include 'session=false'
  end

  it 'gives the child DUDE_GUIDE' do
    script = 'puts "guide=#{ENV.fetch("DUDE_GUIDE", "none")}"'
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
    run = described_class.new(['x'], [24, 80])
    out = read_until(run, /guide=\S+\r?\n/)
    run.code

    expect(out).to include 'guide=1'
  end

  it 'gives the end code of the child' do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', 'exit 3'])
    run = described_class.new(['x'], [24, 80])
    Timeout.timeout(5) { loop { run.read || break } }
    expect(run.code).to eq 3
  end

  it 'kills the child and its grandchild on stop' do
    stub_const('Dude::Guide::Run::DUDE', kill_script)
    run = described_class.new(['x'], [24, 80])
    begin
      out = read_until(run, /(\d+) (\d+)\r?\n/)
      child, grandchild = out.match(/(\d+) (\d+)\r?\n/).captures.map(&:to_i)
      run.stop
      expect([gone?(child), gone?(grandchild)]).to eq [true, true]
    ensure
      run.stop
    end
  end

  it 'ends the whole group when stop comes before the group is up' do
    stub_const('Dude::Guide::Run::DUDE', ['sh', '-c', 'sleep 60 & sleep 60'])
    run = described_class.new(['x'], [24, 80])
    pid = run.instance_variable_get(:@pid)
    Timeout.timeout(5) { sleep 0.01 until Process.getpgid(pid) == pid }
    run.stop
    expect(gone?(pid)).to be true
  end

  it 'returns the code when a background child keeps the output open' do
    stub_const('Dude::Guide::Run::DUDE', background)
    run = described_class.new(['x'], [24, 80])
    child = nil
    begin
      out = read_until(run, /(\d+)\r?\n/)
      child = out[/(\d+)\r?\n/, 1].to_i
      expect(run.code).to eq 0
      run.stop
      expect { Process.kill(0, child) }.not_to raise_error
    ensure
      Process.kill('KILL', child) if child
    end
  end
end
