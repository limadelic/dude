require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'
require 'English'
require 'fileutils'
require 'json'
require 'timeout'
require 'tmpdir'

describe Dude::Minion do
  include RR::DSL

  around do |example|
    Dir.mktmpdir do |home|
      @home = home
      @claude = File.join(home, '.claude')
      sessions = File.join(@claude, 'sessions')
      FileUtils.mkdir_p(File.join(sessions, 'bad.json'))
      row = '{"sessionId":"sid-dune-sage","name":"dune.sage"}'
      File.write(File.join(sessions, '1.json'), row)
      {
        'sid-reed' => 'reed', 'sid-fork' => 'dune.sage ⑂ feat',
        'sid-ghost' => 'ghost.hare', 'sid-dude' => 'dude',
        'sid-plain' => 'work.bee', 'sid-none' => nil
      }.each do |id, name|
        row = JSON.generate('sessionId' => id, 'name' => name)
        File.write(File.join(sessions, "#{id}.json"), row)
      end
      FileUtils.mkdir_p(File.join(@claude, 'dude'))
      roster = {
        'silos' => {
          'dune.sage' => {}, 'reed' => {},
          'dune.sage ⑂ feat' => { 'fork' => true }
        }
      }
      roster_path = File.join(@claude, 'dude', 'roster.json')
      File.write(roster_path, JSON.generate(roster))
      off_path = File.join(@claude, 'dude', 'off.json')
      File.write(off_path, JSON.generate('ghost.hare' => {}))
      stub(IO).select { [[STDIN], [], []] }
      example.run
    end
  end

  def main(id = 'sid-dune-sage')
    JSON.generate('session_id' => id, 'tool_name' => 'Bash', 'tool_input' => {})
  end

  def quiet(text, name = 'dune.sage')
    stub(STDIN).read { text }
    expect { described_class.new(name, @claude).run }.not_to output.to_stdout
    expect { described_class.new(name, @claude).run }.not_to output.to_stderr
  end

  it 'is quiet when stdin is a pipe that never sends' do
    reader, writer = IO.pipe
    out_r, out_w = IO.pipe
    lib = File.expand_path('../../../lib', __dir__)
    code = "require 'dude/minion'; Dude::Minion.new('dune.sage').run"
    cmd = [RbConfig.ruby, '-I', lib, '-e', code]
    pid = Process.spawn(*cmd, in: reader, out: out_w)
    [reader, out_w].each(&:close)
    Timeout.timeout(5) { Process.wait(pid) }
    expect(out_r.read).to eq('')
    expect($CHILD_STATUS.exitstatus).to eq(0)
  ensure
    [writer, out_r].each { |io| io&.close }
  end

  it 'is quiet when the input is broken JSON' do
    quiet('{')
  end

  it 'is quiet when the input is empty' do
    quiet('')
  end

  it 'is quiet when the input is a JSON array' do
    quiet('[]')
  end

  it 'is quiet when the input cannot be read' do
    stub(STDIN).read { raise IOError }
    expect { described_class.new('dune.sage', @claude).run }
      .not_to output.to_stderr
  end

  it 'is quiet when no session holds the id' do
    quiet(main('sid-nope'))
  end

  it 'is quiet when the session file is a directory' do
    quiet(main('sid-bad'))
  end

  it 'is quiet when the session belongs to another dude' do
    quiet(main('sid-dune-sage'), 'dude')
  end

  it 'is quiet for a Bash call of a sub of the dude' do
    quiet(
      JSON.generate(
        'session_id' => 'sid-dune-sage', 'agent_id' => 'a1',
        'tool_name' => 'Bash', 'tool_input' => {}
      )
    )
  end

  it 'is quiet when there is no name' do
    quiet(main('sid-nope'), nil)
  end

  context 'with no name' do
    def hook(id, tool = 'Bash', extra = {})
      base = { 'session_id' => id, 'tool_name' => tool, 'tool_input' => {} }
      text = JSON.generate(base.merge(extra))
      stub(STDIN).read { text }
      described_class.new(nil, @claude).run
    end

    it 'denies the Bash call of each dude' do
      %w[sid-dune-sage sid-reed sid-fork sid-ghost sid-dude].each do |id|
        expect { hook(id) }.to output(/send the minion/).to_stdout
      end
    end

    it 'lets a plain session through' do
      expect { hook('sid-plain') }.not_to output.to_stdout
    end

    it 'lets a session with no name through' do
      expect { hook('sid-none') }.not_to output.to_stdout
    end

    it 'lets a session with no row through' do
      expect { hook('sid-nope') }.not_to output.to_stdout
    end

    it 'lets a sub of a dude through' do
      expect { hook('sid-reed', 'Bash', 'agent_id' => 'a1') }
        .not_to output.to_stdout
    end
  end

  context 'when it is a minion' do
    before do
      @transcript = File.join(@home, 'jobs', 'sid-dune-sage.jsonl')
      @log = File.join(
        @home, 'jobs', 'sid-dune-sage', 'subagents', 'agent-a1.jsonl'
      )
      FileUtils.mkdir_p(File.dirname(@log))
    end

    def log(*rows)
      File.write(@log, rows.map { JSON.generate(_1) }.join("\n"))
    end

    def job(stamp)
      { 'timestamp' => stamp, 'origin' => { 'kind' => 'coordinator' } }
    end

    def call(now, tool = 'Bash', name = 'dune.sage', id = 'sid-dune-sage')
      text = JSON.generate(
        'session_id' => id, 'agent_id' => 'a1',
        'tool_name' => tool, 'transcript_path' => @transcript,
        'tool_input' => {}
      )
      stub(STDIN).read { text }
      stub(Time).now { Time.iso8601(now) }
      described_class.new(name, @claude).run
    end

    def stopped(now, tool = 'Bash', name = 'dune.sage', id = 'sid-dune-sage')
      expect { call(now, tool, name, id) }
        .to output(
          /time is up: report what is done and what is left, then stop/
        ).to_stdout
    end

    def passed(now, tool = 'Bash', name = 'dune.sage', id = 'sid-dune-sage')
      expect { call(now, tool, name, id) }.not_to output.to_stdout
    end

    it 'is let through when there is no log' do
      passed('2026-01-02T03:10:00.000Z')
    end

    it 'is let through for a dude with another name' do
      log(job('2026-01-02T03:00:00.000Z'))
      passed('2026-01-02T03:10:00.000Z', 'Bash', 'dude')
    end

    it 'is stopped at 10 minutes for each dude with no name' do
      log(job('2026-01-02T03:00:00.000Z'))
      %w[sid-dune-sage sid-reed sid-fork sid-ghost sid-dude].each do |id|
        stopped('2026-01-02T03:10:00.000Z', 'Bash', nil, id)
      end
    end

    it 'is let through for a plain session and a session with no name' do
      log(job('2026-01-02T03:00:00.000Z'))
      passed('2026-01-02T03:10:00.000Z', 'Bash', nil, 'sid-plain')
      passed('2026-01-02T03:10:00.000Z', 'Bash', nil, 'sid-none')
    end
  end
end
