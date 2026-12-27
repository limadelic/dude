require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/move_command'
require_relative '../../../../lib/dude/transcript/dude_registry'
require_relative '../../../../lib/dude/loops/agents'
require 'json'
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
    [{ 'name' => 'walter', 'sessionId' => 'w2', 'state' => 'idle' }]
  end
  let(:silos) do
    {
      'walter' => { 'id' => 'old', 'removed' => true },
      'walter2' => { 'id' => 'w3', 'type' => 'solo' }
    }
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
    job = File.join(home, '.claude', 'jobs', 'w2')
    FileUtils.mkdir_p(job)
    File.write(
      File.join(job, 'state.json'),
      JSON.generate('name' => 'walter', 'sessionId' => 'w2')
    )
    write_roster(silos)
  end

  after { ENV['HOME'] = @old_home }

  def write_roster(rows)
    File.write(roster_path, JSON.generate('silos' => rows, 'doms' => doms))
    registry.load
  end

  def tree
    Dir.glob(File.join(home, '**', '*'), File::FNM_DOTMATCH).sort.map do |path|
      [path, File.directory?(path) ? nil : File.binread(path)]
    end
  end

  def refused(words, error, text = nil)
    before = tree
    expect { described_class.new(words, registry).call }
      .to raise_error(error, text)
    expect(tree).to eq(before)
  end

  it 'writes nothing when the dom is unknown' do
    refused(%w[@ walter mv walter2 dom nosuch], Dude::Refusal)
  end

  it 'writes nothing when the name is taken' do
    before = tree
    words = %w[@ walter mv walter2 dom plum]
    expect { described_class.new(words, registry).call }
      .to output("failed: walter2 is there already\n").to_stdout
      .and raise_error(SystemExit) { |error| expect(error.status).to eq(1) }
    expect(tree).to eq(before)
  end

  it 'writes nothing when the name is taken by the takeover' do
    before = tree
    words = %w[@ walter mv walter1 dom plum]
    expect { described_class.new(words, registry).call }
      .to output('').to_stdout
      .and raise_error(SystemExit) { |error| expect(error.status).to eq(1) }
    expect(tree).to eq(before)
  end

  it 'writes nothing when the dude has no transcript' do
    refused(%w[@ walter mv plum], Dude::Dom::Unknown, /no transcript for w2/)
  end

  context 'when the renamed dude has no transcript' do
    let(:silos) { { 'walter' => { 'id' => 'w2', 'type' => 'core' } } }

    it 'writes nothing' do
      refused(
        %w[@ walter mv walter3 dom plum], Dude::Dom::Unknown,
        /no transcript for w2/
      )
    end
  end

  context 'when a live fork has no transcript' do
    let(:silos) do
      {
        'walter' => { 'id' => 'old', 'removed' => true },
        'walter ⑂ dew' => {
          'id' => 'd1', 'type' => 'core', 'parent' => 'walter', 'dom' => nil
        }
      }
    end

    before do
      write_job('walter ⑂ dew', 'd1')
      write_transcript('w2')
    end

    it 'writes nothing when the fork has no transcript' do
      refused(%w[@ walter mv plum], Dude::Dom::Unknown, /no transcript for d1/)
    end
  end

  def write_job(name, id)
    dir = File.join(home, '.claude', 'jobs', id)
    FileUtils.mkdir_p(dir)
    File.write(
      File.join(dir, 'state.json'),
      JSON.generate('name' => name, 'sessionId' => id)
    )
  end

  def write_transcript(id)
    dir = File.join(home, '.claude', 'projects', '-elsewhere')
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, "#{id}.jsonl"), '')
  end

  context 'when an off fork follows the dude' do
    let(:silos) do
      {
        'walter' => { 'id' => 'old', 'removed' => true },
        'walter ⑂ dew' => {
          'id' => 'd1', 'type' => 'core', 'parent' => 'walter', 'dom' => nil
        }
      }
    end

    before { write_transcript('w2') }

    it 'writes nothing when the fork is off' do
      refused(%w[@ walter mv plum], Dude::Dom::Unknown, /is off/)
    end
  end
end
