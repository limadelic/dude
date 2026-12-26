require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/creation'
require_relative '../../../lib/dude/transcript/dude_registry'

describe Dude::Dudes::Creation do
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
    stub(Dude::Dudes::Start).new { start }
    stub(start).call { answers.shift.call }
    stub(Dude::Dudes::TranscriptWait).new(id) { waiter }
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
end
