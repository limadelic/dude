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

    it 'denies the Edit call of a dude' do
      expect { hook('sid-reed', 'Edit') }.to output(/send the minion/).to_stdout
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

    it 'lets a dude edit its own local' do
      own = File.join(@home, 'reed', 'CLAUDE.local.md')
      FileUtils.mkdir_p(File.dirname(own))
      File.write(own, '')
      stub(Dude::Local::Resolver).path_of('reed') { own }
      input = { 'tool_input' => { 'file_path' => own } }
      expect { hook('sid-reed', 'Edit', input) }.not_to output.to_stdout
    end

    it 'denies each search, web and notebook tool of a dude' do
      %w[Grep Glob WebSearch WebFetch NotebookEdit mcp__x__y].each do |tool|
        expect { hook('sid-reed', tool) }
          .to output(/permissionDecisionReason":"send the minion"/).to_stdout
      end
    end

    it 'asks a dude for only what it needs when it reads a file' do
      paths = ['/x/notes.txt', '/x/pic.png', '/x/.claude/agents/k.md', nil]
      paths.each do |path|
        input = { 'tool_input' => { 'file_path' => path } }
        expect { hook('sid-reed', 'Read', input) }
          .to output(/ask for only what you need/).to_stdout
      end
    end

    it 'lets a dude read a CLAUDE file, a plan, a skill or a command' do
      %w[
        /x/CLAUDE.md /x/CLAUDE.local.md /x/CLAUDE.local.reed.md
        /x/.claude/plans/a.md /x/.claude/skills/s/SKILL.md
        /x/.claude/commands/c.md
      ].each do |path|
        input = { 'tool_input' => { 'file_path' => path } }
        expect { hook('sid-reed', 'Read', input) }.not_to output.to_stdout
      end
    end

    it 'lets SendMessage and Monitor through' do
      %w[SendMessage Monitor].each do |tool|
        expect { hook('sid-reed', tool) }.not_to output.to_stdout
      end
    end

    def write_agent(text)
      dir = File.join(@claude, 'agents')
      FileUtils.mkdir_p(dir)
      File.write(File.join(dir, 'k.md'), text)
    end

    def file_with(model)
      write_agent("---\nname: k\nmodel: #{model}\n---\nbody\n")
    end

    def file_without_model
      write_agent("---\nname: k\n---\nbody\n")
    end

    def agent_call(model = nil)
      tool = { 'run_in_background' => true, 'subagent_type' => 'k' }
      tool['model'] = model if model
      { 'cwd' => File.join(@home, 'work'), 'tool_input' => tool }
    end

    def passes_agent(input)
      expect { hook('sid-reed', 'Agent', input) }.not_to output.to_stdout
    end

    def refuses_model(input)
      expect { hook('sid-reed', 'Agent', input) }
        .to output(/send the minion with model haiku/).to_stdout
    end

    it 'lets a background haiku Agent call through with no file' do
      passes_agent(agent_call('haiku'))
    end

    it 'refuses a background Agent call on sonnet or opus with no file' do
      refuses_model(agent_call('sonnet'))
      refuses_model(agent_call('opus'))
    end

    it 'refuses a background Agent call with no model and no file' do
      refuses_model(agent_call)
    end

    it 'refuses a call with no model when the file has no model line' do
      file_without_model
      refuses_model(agent_call)
    end

    it 'lets a call with no model through when the file is on haiku' do
      file_with('haiku')
      passes_agent(agent_call)
    end

    it 'lets a call with no model through when the file is on opus' do
      file_with('opus')
      passes_agent(agent_call)
    end

    it 'refuses a call with no model when the file is on sonnet' do
      file_with('sonnet')
      refuses_model(agent_call)
    end

    it 'lets a haiku call through whatever the file says' do
      file_with('sonnet')
      passes_agent(agent_call('haiku'))
    end

    it 'refuses a sonnet call whatever the file says' do
      file_with('opus')
      refuses_model(agent_call('sonnet'))
    end

    it 'refuses an opus call when the file is not on opus' do
      file_with('haiku')
      refuses_model(agent_call('opus'))
    end

    it 'lets an opus call through when the file is on opus' do
      file_with('opus')
      passes_agent(agent_call('opus'))
    end

    it 'refuses an opus call when the file is on sonnet' do
      file_with('sonnet')
      refuses_model(agent_call('opus'))
    end

    it 'lets a call through when the file is there but cannot be read' do
      FileUtils.mkdir_p(File.join(@claude, 'agents', 'k.md'))
      passes_agent(agent_call)
    end

    it 'lets a claude-haiku call through with no file' do
      passes_agent(agent_call('claude-haiku-5-5'))
    end

    it 'lets a claude-opus call through when the file is on claude-opus' do
      file_with('claude-opus-5-6')
      passes_agent(agent_call('claude-opus-5-6'))
    end

    it 'lets a call with no model through when the file is on claude-haiku' do
      file_with('claude-haiku-5-5')
      passes_agent(agent_call)
    end

    it 'refuses a claude-opus call with no file' do
      refuses_model(agent_call('claude-opus-5-6'))
    end

    it 'refuses a claude-opus call when the file is on haiku' do
      file_with('haiku')
      refuses_model(agent_call('claude-opus-5-6'))
    end

    it 'reads the file of the project before the one of the home' do
      file_with('sonnet')
      project = File.join(@home, 'work', '.claude', 'agents')
      FileUtils.mkdir_p(project)
      File.write(File.join(project, 'k.md'), "---\nmodel: haiku\n---\n")
      passes_agent(agent_call)
    end

    it 'denies an Agent call that is not in the background' do
      agent = { 'run_in_background' => false }
      input = { 'tool_input' => agent }
      expect { hook('sid-reed', 'Agent', input) }
        .to output(/send the minion in the background/).to_stdout
    end

    it 'lets an Agent call with no background field through' do
      passes_agent({ 'tool_input' => { 'model' => 'haiku' } })
    end

    it 'denies a background fork' do
      agent = { 'run_in_background' => true, 'subagent_type' => 'fork' }
      input = { 'tool_input' => agent }
      expect { hook('sid-reed', 'Agent', input) }
        .to output(/send a haiku minion, not a fork/).to_stdout
    end

    it 'lets an Agent call with broken input through' do
      input = { 'tool_input' => 'text' }
      expect { hook('sid-reed', 'Agent', input) }.not_to output.to_stdout
    end

    def read_of(path, cwd = nil)
      { 'cwd' => cwd, 'tool_input' => { 'file_path' => path } }
    end

    it 'refuses a dotdot path that climbs out of a plan folder' do
      input = read_of('/x/.claude/plans/../../secret.txt')
      expect { hook('sid-reed', 'Read', input) }
        .to output(/ask for only what you need/).to_stdout
    end

    it 'refuses a relative dotdot path out of the cwd' do
      input = read_of('../../secret.txt', '/x/.claude/plans')
      expect { hook('sid-reed', 'Read', input) }
        .to output(/ask for only what you need/).to_stdout
    end

    it 'reads a relative skill path from the cwd of a .claude folder only' do
      free = read_of('skills/s/SKILL.md', '/x/.claude')
      expect { hook('sid-reed', 'Read', free) }.not_to output.to_stdout
      work = read_of('skills/s/SKILL.md', '/x/work')
      expect { hook('sid-reed', 'Read', work) }
        .to output(/ask for only what you need/).to_stdout
    end

    it 'refuses a plan folder that is not directly below .claude' do
      input = read_of('/w/skills/.claude/private.md')
      expect { hook('sid-reed', 'Read', input) }
        .to output(/ask for only what you need/).to_stdout
    end

    it 'lets a skill directly below the .claude of a silo through' do
      path = '/w/silos/reed/.claude/skills/s/SKILL.md'
      expect { hook('sid-reed', 'Read', read_of(path)) }.not_to output.to_stdout
    end

    it 'refuses a CLAUDE file with any other name' do
      %w[/x/CLAUDE.notes.md /x/CLAUDE.md.md].each do |path|
        expect { hook('sid-reed', 'Read', read_of(path)) }
          .to output(/ask for only what you need/).to_stdout
      end
    end

    it 'lets a file link through when its real path is a free one' do
      skill = File.join(@home, 'store', '.claude', 'skills', 's', 'SKILL.md')
      FileUtils.mkdir_p(File.dirname(skill))
      File.write(skill, '')
      link = File.join(@home, 'x', 'SKILL.md')
      FileUtils.mkdir_p(File.dirname(link))
      File.symlink(skill, link)
      expect { hook('sid-reed', 'Read', read_of(link)) }.not_to output.to_stdout
    end

    it 'lets a folder link to .claude through' do
      claude = File.join(@home, 'store', '.claude')
      skill = File.join(claude, 'skills', 's', 'SKILL.md')
      FileUtils.mkdir_p(File.dirname(skill))
      File.write(skill, '')
      File.symlink(claude, File.join(@home, 'link'))
      path = File.join(@home, 'link', 'skills', 's', 'SKILL.md')
      expect { hook('sid-reed', 'Read', read_of(path)) }.not_to output.to_stdout
    end

    it 'refuses an MCP call or a notebook edit on the own local' do
      own = File.join(@home, 'reed', 'CLAUDE.local.md')
      FileUtils.mkdir_p(File.dirname(own))
      File.write(own, '')
      stub(Dude::Local::Resolver).path_of('reed') { own }
      %w[mcp__x__y NotebookEdit].each do |tool|
        input = { 'tool_input' => { 'file_path' => own } }
        expect { hook('sid-reed', tool, input) }
          .to output(/permissionDecisionReason":"send the minion"/).to_stdout
      end
    end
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

    it 'is let through at 9 minutes of its job' do
      log(job('2026-01-02T03:00:00.000Z'))
      passed('2026-01-02T03:09:00.000Z')
    end

    it 'is stopped at 10 minutes of its job' do
      log(job('2026-01-02T03:00:00.000Z'))
      stopped('2026-01-02T03:10:00.000Z')
    end

    it 'counts from line 1 when the log has no coordinator line' do
      log({ 'timestamp' => '2026-01-02T03:00:00.000Z' })
      stopped('2026-01-02T03:10:00.000Z')
    end

    it 'lets through a newest job with no stamp, after an old job' do
      log(
        job('2026-01-02T03:00:00.000Z'),
        { 'origin' => { 'kind' => 'coordinator' } }
      )
      passed('2026-01-02T03:10:00.000Z')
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
