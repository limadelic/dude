require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/new_command'

require 'fileutils'
require 'json'
require 'tmpdir'

describe 'a new fork beside its parent' do
  around do |example|
    Dir.mktmpdir('beside') do |home|
      saved = ENV.fetch('HOME', nil)
      ENV['HOME'] = @home = home
      example.run
      ENV['HOME'] = saved
    end
  end

  let(:claude) { File.join(@home, '.claude') }
  let(:dom_path) { File.join(@home, 'plum') }
  let(:label) { File.join(@home, 'work', '🐇 plum') }
  let(:doms) { { 'plum' => { 'path' => dom_path, 'label' => label } } }
  let(:oak) { { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' } }
  let(:silos) { { 'oak' => oak } }
  let(:start) { double(call: 'k9') }
  let(:roster) { File.join(@home, 'roster.json') }

  before do
    Dude::Transcript::DudeRegistry.path = roster
    write_json(roster, 'silos' => silos, 'doms' => doms)
    FileUtils.mkdir_p([dom_path, label])
    write_job('oak', 'o1', label, 'oak', 'blue')
    write_job('fork', 'k9', dom_path, 'oak ⑂ feat')
    write_transcript(label, 'o1')
    write_transcript(dom_path, 'k9')
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { [] }
    allow(Dude::Local::Resolver).to receive(:path_of) { nil }
    allow(Dude::Dudes::StartFolder).to receive(:of) { dom_path }
    allow(Dude::Dudes::ForkStart).to receive(:new).and_return(start)
    wait = double(call: true)
    allow(Dude::Dudes::TranscriptWait).to receive(:new).and_return(wait)
  end

  after { Dude::Transcript::DudeRegistry.path = nil }

  def write_json(path, data)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, JSON.generate(data))
  end

  def write_job(dir, id, cwd, name, color = nil)
    job = { 'sessionId' => id, 'cwd' => cwd, 'name' => name, 'color' => color }
    write_json(File.join(claude, 'jobs', dir, 'state.json'), job.compact)
  end

  def write_transcript(cwd, id)
    folder = File.join(claude, 'projects', cwd.gsub(%r{[/.]}, '-'))
    FileUtils.mkdir_p(folder)
    File.write(File.join(folder, "#{id}.jsonl"), "{}\n")
  end

  def state(dir)
    JSON.parse(File.read(File.join(claude, 'jobs', dir, 'state.json')))
  end

  def run_new
    registry = Dude::Transcript::DudeRegistry.new.tap(&:load)
    Dude::Helpers::NewCommand.new(%w[@ oak new fork feat], registry).call
  end

  it 'moves the fork to the label with a link at the old place' do
    expect { run_new }.to output(/made: oak ⑂ feat/).to_stdout
    moved = File.join(claude, 'projects', label.gsub(%r{[/.]}, '-'), 'k9.jsonl')
    folder = dom_path.gsub(%r{[/.]}, '-')
    old = File.join(claude, 'projects', folder, 'k9.jsonl')
    expect(File.exist?(moved)).to be true
    expect(File.symlink?(old)).to be true
    expect(state('fork').fetch('cwd')).to eq label
  end

  it 'leaves the parent as it was' do
    expect { run_new }.to output(/made/).to_stdout
    expect(state('oak')).to eq(
      'sessionId' => 'o1', 'cwd' => label, 'name' => 'oak', 'color' => 'blue'
    )
  end

  it 'puts the blue of the parent on the fork' do
    expect { run_new }.to output(/made/).to_stdout
    expect(state('fork').fetch('color')).to eq 'blue'
  end

  context 'when the parent has no dom' do
    let(:silos) { { 'oak' => { 'id' => 'o1', 'type' => 'core' } } }
    let(:doms) { {} }

    it 'makes the fork with no sort' do
      expect(Dude::Dom::Sort).not_to receive(:new)
      expect { run_new }.to output(/made/).to_stdout
    end
  end
end
