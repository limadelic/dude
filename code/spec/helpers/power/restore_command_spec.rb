require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/restore_command'
require_relative '../../examples/usage_examples'

describe Dude::Helpers::Power::RestoreCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ otter -rm] }
  let(:registry) { Object.new }
  let(:retire) { Object.new }

  before do
    stub(Dude::Helpers::Power::RetireCommand).new(words, registry) { retire }
  end

  describe '#call' do
    it 'brings the dudes back' do
      mock(retire).restore
      sut.call
    end
  end
end

describe Dude::Helpers::Power::RestoreCommand, 'when the set is everybody' do
  it 'refuses it before it brings anything back' do
    expect { described_class.new(%w[-rm ls], Object.new).call }
      .to raise_error(SystemExit)
  end
end

describe Dude::Helpers::Power::RestoreCommand,
  'when the caller is one of the dudes' do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ otter -rm] }
  let(:registry) { Object.new }
  let(:retired) { Object.new }
  let(:selection) { Object.new }
  let(:writer) { Object.new }
  let(:relaunch) { Object.new }
  let(:launched) { [] }
  let(:roster) do
    {
      'gull' => { 'id' => 'g1', 'dom' => 'plum' },
      'otter' => { 'id' => 'o1', 'dom' => 'plum' }
    }
  end

  before do
    stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { 'g1' }
    stub(Dude::Dudes::Aside).takeover { nil }
    stub(Dude::Helpers::Selection).new(words, retired) { selection }
    stub(selection).dude_names { %w[gull otter] }
    stub(registry).retired { retired }
    stub(retired).roster { roster }
    stub(retired).parentage { Dude::Dudes::Parentage.new(roster) }
    stub(retired).doms { { 'plum' => { 'path' => '/fixture/plum' } } }
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).restore { nil }
    stub(Dude::Dudes::Birth::StartFolder).of { '/fixture/plum' }
    stub(Dude::Helpers::Power::Relaunch).new { |targets|
      launched.concat(targets.map(&:first))
      relaunch
    }
    stub(relaunch).call { launched.map { |name| [name, :ok, nil] } }
  end

  describe '#call' do
    it 'brings the caller back last' do
      expect { sut.call }.to output("back: otter\nback: gull\n").to_stdout
    end
  end
end
