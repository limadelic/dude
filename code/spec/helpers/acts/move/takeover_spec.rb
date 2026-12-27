require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/move_command'
require_relative '../../../../lib/dude/transcript/dude_registry'
require_relative '../../../../lib/dude/loops/agents'
require 'json'
require 'stringio'
require 'tmpdir'
require 'fileutils'

describe Dude::Helpers::Acts::MoveCommand do
  include RR::DSL

  let(:home) { Dir.mktmpdir }
  let(:dude_dir) { File.join(home, '.claude', 'dude') }
  let(:roster_path) { File.join(dude_dir, 'roster.json') }
  let(:registry) do
    Dude::Transcript::DudeRegistry.new(roster_path).tap(&:load)
  end
  let(:agents) { Object.new }
  let(:live) do
    [
      {
        'name' => 'walter', 'sessionId' => 'w2', 'state' => 'idle', 'pid' => 1
      },
      {
        'name' => 'walter ⑂ dew', 'sessionId' => 'd1', 'state' => 'idle',
        'pid' => 2
      }
    ]
  end
  let(:silos) do
    { 'walter' => { 'id' => 'old', 'removed' => true, 'type' => 'solo' } }
  end
  let(:doms) { { 'plum' => { 'label' => '~/dom/plum🎳' } } }

  before do
    @old_home = ENV['HOME']
    ENV['HOME'] = home
    ENV.delete('CLAUDE_CODE_SESSION_ID')
    stub(Dude::Transcript::DudeRegistry).path { roster_path }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows { live }
    FileUtils.mkdir_p(dude_dir)
    write_job('walter', 'w2')
    write_session('w2', 'walter')
    write_transcript('w2')
    write_roster(silos)
  end

  after { ENV['HOME'] = @old_home }

  def write_roster(rows)
    File.write(roster_path, JSON.generate('silos' => rows, 'doms' => doms))
    registry.load
  end

  def write_job(name, id)
    dir = File.join(home, '.claude', 'jobs', id)
    FileUtils.mkdir_p(dir)
    File.write(
      File.join(dir, 'state.json'),
      JSON.generate('name' => name, 'sessionId' => id)
    )
  end

  def write_session(id, name)
    dir = File.join(home, '.claude', 'sessions')
    FileUtils.mkdir_p(dir)
    File.write(
      File.join(dir, "#{id}.json"),
      JSON.generate('sessionId' => id, 'name' => name)
    )
  end

  def write_transcript(id)
    dir = File.join(home, '.claude', 'projects', '-elsewhere')
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, "#{id}.jsonl"), '')
  end

  def json_files(dir)
    pattern = File.join(home, '.claude', dir, '**', '*.json')
    Dir.glob(pattern).sort.to_h do |path|
      [path.delete_prefix(home), JSON.load_file(path)]
    end
  end

  def state
    {
      'roster' => JSON.load_file(roster_path)['silos'],
      'sessions' => json_files('sessions'),
      'jobs' => json_files('jobs')
    }
  end

  def run_mv(words)
    original, $stdout = $stdout, StringIO.new
    described_class.new(words, registry).call
    $stdout.string
  ensure
    $stdout = original
  end

  context 'when a removed walter and a live walter share a name' do
    before do
      write_job('walter', 'old')
      write_session('old', 'walter')
      write_transcript('old')
    end

    it 'prints one line for the dude when it has no fork' do
      stub(agents).rows { [live.first] }
      expect(run_mv(%w[@ walter mv sage]))
        .to eq("walter is walter1 now\nwalter is sage now\n")
    end

    it 'keeps the removed walter as walter1 with its own files' do
      run_mv(%w[@ walter mv sage])
      expect(state['roster']['walter1']).to include('id' => 'old')
      expect(state['sessions']['/.claude/sessions/old.json'])
        .to include('name' => 'walter1')
      expect(state['jobs']['/.claude/jobs/old/state.json'])
        .to include('name' => 'walter1')
    end

    it 'renames the live walter to sage with its own files' do
      run_mv(%w[@ walter mv sage])
      expect(state['sessions']['/.claude/sessions/w2.json'])
        .to include('name' => 'sage')
      expect(state['jobs']['/.claude/jobs/w2/state.json'])
        .to include('name' => 'sage')
    end
  end

  context 'when a fork has the removed walter as parent' do
    let(:silos) do
      {
        'walter' => { 'id' => 'old', 'removed' => true, 'type' => 'solo' },
        'walter ⑂ dew' => {
          'id' => 'd1', 'type' => 'core', 'parent' => 'walter', 'dom' => nil
        }
      }
    end

    before do
      write_job('walter ⑂ dew', 'd1')
      write_session('d1', 'walter ⑂ dew')
      write_transcript('d1')
    end

    it 'moves the live walter to plum and the fork stays with walter1' do
      run_mv(%w[@ walter mv dom plum])
      expect(rows_of(state['roster']))
        .to eq('walter1' => ['old', true], 'walter1 ⑂ dew' => ['d1', false])
      expect(state['jobs']['/.claude/jobs/w2/state.json'])
        .to include('name' => 'walter')
    end

    it 'renames the live walter to sage and the fork stays with walter1' do
      run_mv(%w[@ walter mv sage dom plum])
      expect(rows_of(state['roster']))
        .to eq('walter1' => ['old', true], 'walter1 ⑂ dew' => ['d1', false])
      expect(state['jobs']['/.claude/jobs/w2/state.json'])
        .to include('name' => 'sage')
    end

    it 'names the fork that goes aside on the line after its parent' do
      expect(run_mv(%w[@ walter mv sage])).to start_with(
        "walter is walter1 now\nwalter ⑂ dew is walter1 ⑂ dew now\n"
      )
    end
  end

  context 'when the roster id differs from the live session id' do
    let(:silos) { { 'walter' => { 'id' => 'x9', 'type' => 'solo' } } }

    it 'renames and moves to plum with the job under the new name' do
      expect { run_mv(%w[@ walter mv sage dom plum]) }.not_to raise_error
      expect(state['jobs']['/.claude/jobs/w2/state.json'])
        .to include('name' => 'sage')
    end
  end

  def rows_of(roster)
    roster.to_h { |name, row| [name, [row['id'], row['removed'] || false]] }
  end

  context 'matrix: removed and live walter, no fork' do
    {
      'mv sage' => [%w[@ walter mv sage], { 'walter1' => ['old', true] }],
      'mv dom plum' => [
        %w[@ walter mv dom plum], { 'walter1' => ['old', true] }
      ],
      'mv sage dom plum' => [
        %w[@ walter mv sage dom plum], { 'walter1' => ['old', true] }
      ]
    }.each do |label, (words, expected)|
      it "#{label} ends with the roster keys, ids and removed marks" do
        expect { run_mv(words) }.not_to raise_error
        expect(rows_of(state['roster'])).to eq(expected)
      end
    end
  end

  context 'matrix: removed and live walter, with a fork' do
    let(:silos) do
      {
        'walter' => { 'id' => 'old', 'removed' => true, 'type' => 'solo' },
        'walter ⑂ dew' => {
          'id' => 'd1', 'type' => 'core', 'parent' => 'walter', 'dom' => nil
        }
      }
    end

    before do
      write_job('walter ⑂ dew', 'd1')
      write_session('d1', 'walter ⑂ dew')
      write_transcript('d1')
    end

    {
      'mv sage' => [
        %w[@ walter mv sage],
        { 'walter1' => ['old', true], 'walter1 ⑂ dew' => ['d1', false] }
      ],
      'mv dom plum' => [
        %w[@ walter mv dom plum],
        { 'walter1' => ['old', true], 'walter1 ⑂ dew' => ['d1', false] }
      ],
      'mv sage dom plum' => [
        %w[@ walter mv sage dom plum],
        { 'walter1' => ['old', true], 'walter1 ⑂ dew' => ['d1', false] }
      ]
    }.each do |label, (words, expected)|
      it "#{label} ends with the roster keys, ids and removed marks" do
        expect { run_mv(words) }.not_to raise_error
        expect(rows_of(state['roster'])).to eq(expected)
      end
    end
  end

  context 'when a fork has the live walter as parent' do
    let(:silos) do
      {
        'walter' => { 'id' => 'w2', 'type' => 'solo' },
        'walter ⑂ dew' => {
          'id' => 'd1', 'type' => 'core', 'parent' => 'walter', 'dom' => nil
        }
      }
    end

    before do
      write_job('walter ⑂ dew', 'd1')
      write_session('d1', 'walter ⑂ dew')
      write_transcript('d1')
    end

    it 'moves walter and its fork to plum' do
      run_mv(%w[@ walter mv dom plum])
      expect(state['roster'].values.map { |row| row['dom'] })
        .to all(eq('plum'))
    end

    context 'when it gets a new name too' do
      let(:moved) do
        {
          'sage' => ['w2', 'plum', nil],
          'sage ⑂ dew' => %w[d1 plum sage]
        }
      end
      let(:rows) do
        state['roster'].transform_values { |r| r.values_at(*%w[id dom parent]) }
      end

      before { run_mv(%w[@ walter mv sage dom plum]) }

      it('moves sage and its fork to plum') { expect(rows).to eq(moved) }
    end
  end
end
