require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/birth/creation'
require_relative '../../../../../lib/dude/transcript/dude_registry'

describe Dude::Dudes::Birth::Creation do
  include RR::DSL

  let(:folder) { Dir.mktmpdir('creation') }
  let(:roster_path) { File.join(folder, 'roster.json') }
  let(:home_path) { File.join(folder, '.claude', 'dudes', 'robin') }
  let(:registry) { Dude::Transcript::DudeRegistry.new(roster_path) }
  let(:agents) { Object.new }
  let(:start) { Object.new }
  let(:waiter) { Object.new }
  let(:id) { '1f23195b-1111-4222-8333-444455556666' }
  let(:answers) { [-> { raise Interrupt }, -> { id }] }

  def make = described_class.new('robin', nil, registry, nil)

  def rows
    return {} unless File.exist?(roster_path)

    JSON.load_file(roster_path).fetch('silos')
  end

  before do
    stub(Dude::Transcript::DudeRegistry).path { roster_path }
    stub(Dude::Homes).start { folder }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { [] }
    stub(Dude::Dudes::Birth::Start).new { start }
    stub(start).call { answers.shift.call }
    stub(Dude::Dudes::Birth::TranscriptWait).new(id) { waiter }
    stub(waiter).call { true }
  end

  it 'makes the dude after an interrupt left no home and no row' do
    expect do
      expect { make.call }.to raise_error(SystemExit)
    end.to output("failed: interrupted\n").to_stdout
    expect(File.exist?(home_path)).to be false
    expect(File.exist?(File.join(folder, '.claude'))).to be false
    expect(rows).not_to include('robin')
    expect { make.call }.to output("made: robin\n").to_stdout
  end

  context 'when a live dude shares the home of a removed one' do
    let(:home) { File.join(folder, '.claude', 'dudes', 'walter') }
    let(:kate) { { 'id' => 'k1', 'type' => 'solo', 'home' => home } }
    let(:gone) do
      { 'id' => 'w1', 'type' => 'solo', 'home' => home, 'removed' => true }
    end
    let(:walter) { described_class.new('walter', nil, registry, nil) }

    before do
      FileUtils.mkdir_p(home)
      File.write(File.join(home, 'CLAUDE.md'), "kate's claude\n")
      File.write(File.join(home, 'CLAUDE.local.md'), "kate's local\n")
      roster = { 'silos' => { 'kate' => kate, 'walter' => gone }, 'doms' => {} }
      File.write(roster_path, JSON.generate(roster))
      registry.load
    end

    def kate_files
      Dir.glob(File.join(home, '*')).to_h { [_1, File.binread(_1)] }
    end

    context 'when the start is good' do
      let(:answers) { [-> { id }] }

      it 'keeps the files of kate byte for byte' do
        before_files = kate_files
        walter.call
        expect(kate_files).to eq before_files
      end
    end

    context 'when the start fails' do
      let(:answers) { [-> { raise Interrupt }] }

      it 'keeps the files of kate byte for byte' do
        before_files = kate_files
        expect { walter.call }.to raise_error(SystemExit)
        expect(kate_files).to eq before_files
      end
    end
  end
end
