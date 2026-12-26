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

  def gone?(pid)
    Timeout.timeout(5) { loop { Process.kill(0, pid) } }
    false
  rescue Errno::ESRCH
    true
  end

  it 'does not give the child the claude session id' do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
    run = described_class.new(['x'], [24, 80])
    out = +''
    Timeout.timeout(5) { loop { out << (run.read || break) } }
    run.code
    expect(out).to include 'session=false'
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
    out = +''
    Timeout.timeout(5) do
      loop do
        out << (run.read || break)
        break if out.match?(/\d+\s+\d+/)
      end
    end
    child, grandchild = out.match(/(\d+)\s+(\d+)/).captures.map(&:to_i)
    run.stop
    expect([gone?(child), gone?(grandchild)]).to eq [true, true]
  end
end
