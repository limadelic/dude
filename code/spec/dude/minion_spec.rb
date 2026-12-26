require_relative '../spec_helper'
require_relative '../../lib/dude/minion'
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
    lib = File.expand_path('../../lib', __dir__)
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

  context 'when it edits a file' do
    before do
      @own = File.join(@home, 'dune', 'CLAUDE.local.md')
      @other = File.join(@home, 'reef', 'CLAUDE.local.md')
      [@own, @other].each do |path|
        FileUtils.mkdir_p(File.dirname(path))
        File.write(path, '')
      end
      stub(Dude::Local::Resolver).path_of('dune.sage') { @own }
    end

    def edit(path)
      text = JSON.generate(
        'session_id' => 'sid-dune-sage', 'tool_name' => 'Edit',
        'cwd' => @home, 'tool_input' => { 'file_path' => path }
      )
      stub(STDIN).read { text }
      described_class.new('dune.sage', @claude).run
    end

    def allowed(path) = expect { edit(path) }.not_to(output.to_stdout)

    def denied(path) = expect { edit(path) }.to(output(/deny/).to_stdout)

    it 'can edit its own local' do
      allowed(@own)
    end

    it 'can edit its own local through dots' do
      allowed(File.join(@home, 'reef', '..', 'dune', 'CLAUDE.local.md'))
    end

    it 'can edit its own local through a link' do
      File.symlink(File.dirname(@own), File.join(@home, 'link'))
      allowed(File.join(@home, 'link', 'CLAUDE.local.md'))
    end

    it 'can make its own local when it is missing' do
      File.delete(@own)
      allowed(@own)
    end

    it 'cannot edit another local' do
      denied(@other)
    end

    it 'cannot reach another file through a link' do
      File.symlink(@other, File.join(@home, 'dune', 'link.md'))
      denied(File.join(@home, 'dune', 'link.md'))
    end

    it 'cannot go through a link and back up' do
      FileUtils.mkdir_p(File.join(@home, 'reef', 'sub'))
      File.symlink(
        File.join(@home, 'reef', 'sub'),
        File.join(@home, 'dune', 'in')
      )
      denied(File.join(@home, 'dune', 'in', '..', 'CLAUDE.local.md'))
    end

    it 'cannot go up from a link to a folder beside its own local' do
      FileUtils.mkdir_p(File.join(@home, 'dune', 'sub'))
      File.symlink(
        File.join(@home, 'dune', 'sub'),
        File.join(@home, 'reef', 'out')
      )
      denied(File.join(@home, 'reef', 'out', '..', 'CLAUDE.local.md'))
    end

    it 'cannot edit by a relative path' do
      Dir.chdir(File.dirname(@own)) { denied('CLAUDE.local.md') }
    end

    it 'cannot edit with no path' do
      denied(nil)
    end

    it 'cannot run Bash with its own local as a file' do
      text = JSON.generate(
        'session_id' => 'sid-dune-sage', 'tool_name' => 'Bash',
        'tool_input' => { 'file_path' => @own }
      )
      stub(STDIN).read { text }
      expect { described_class.new('dune.sage', @claude).run }
        .to output(/deny/).to_stdout
    end

    it 'cannot edit when it has no local' do
      stub(Dude::Local::Resolver).path_of('dune.sage') { nil }
      denied(@own)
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

    def call(now, tool = 'Bash', name = 'dune.sage')
      text = JSON.generate(
        'session_id' => 'sid-dune-sage', 'agent_id' => 'a1',
        'tool_name' => tool, 'transcript_path' => @transcript,
        'tool_input' => {}
      )
      stub(STDIN).read { text }
      stub(Time).now { Time.iso8601(now) }
      described_class.new(name, @claude).run
    end

    def stopped(now, tool = 'Bash', name = 'dune.sage')
      expect { call(now, tool, name) }.to output(
        /time is up: report what is done and what is left, then stop/
      ).to_stdout
    end

    def passed(now, tool = 'Bash', name = 'dune.sage')
      expect { call(now, tool, name) }.not_to output.to_stdout
    end

    it 'is let through at 9 minutes of its job' do
      log(job('2026-01-02T03:00:00.000Z'))
      passed('2026-01-02T03:09:00.000Z')
    end

    it 'is stopped at 10 minutes of its job' do
      log(job('2026-01-02T03:00:00.000Z'))
      stopped('2026-01-02T03:10:00.000Z')
    end

    it 'counts from the newest job' do
      log(job('2026-01-02T03:00:00.000Z'), job('2026-01-02T03:30:00.000Z'))
      passed('2026-01-02T03:35:00.000Z')
      stopped('2026-01-02T03:40:00.000Z')
    end

    it 'does not move the clock with a queued message' do
      log(
        job('2026-01-02T03:00:00.000Z'),
        {
          'type' => 'attachment', 'timestamp' => '2026-01-02T03:08:00.000Z',
          'attachment' => { 'origin' => { 'kind' => 'coordinator' } }
        }
      )
      stopped('2026-01-02T03:10:00.000Z')
    end

    it 'does not move the clock with a task notification' do
      log(
        job('2026-01-02T03:00:00.000Z'),
        {
          'timestamp' => '2026-01-02T03:08:00.000Z',
          'origin' => { 'kind' => 'task-notification' }
        }
      )
      stopped('2026-01-02T03:10:00.000Z')
    end

    it 'takes the next timestamp when the mark has none' do
      log(
        { 'origin' => { 'kind' => 'coordinator' } },
        { 'timestamp' => '2026-01-02T03:00:00.000Z' }
      )
      passed('2026-01-02T03:09:00.000Z')
      stopped('2026-01-02T03:10:00.000Z')
    end

    it 'skips a bad line' do
      File.write(@log, "{\n#{JSON.generate(job('2026-01-02T03:00:00.000Z'))}")
      stopped('2026-01-02T03:10:00.000Z')
    end

    it 'is let through when there is no log' do
      passed('2026-01-02T03:10:00.000Z')
    end

    it 'is let through for a dude with another name' do
      log(job('2026-01-02T03:00:00.000Z'))
      passed('2026-01-02T03:10:00.000Z', 'Bash', 'dude')
    end

    it 'is let through for SendMessage and StructuredOutput' do
      log(job('2026-01-02T03:00:00.000Z'))
      passed('2026-01-02T03:10:00.000Z', 'SendMessage')
      passed('2026-01-02T03:10:00.000Z', 'StructuredOutput')
    end
  end
end
