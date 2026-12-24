require_relative '../spec_helper'
require_relative '../../lib/dude/switch_name'

describe Dude::SwitchName do
  let(:roster) do
    {
      'eli' => {}, 'silo ⑂ local' => {}, 'elle' => { 'dom' => 'plum' },
      'elita.benito' => {}, 'mill.arana' => {}, 'quijote.arana' => {}
    }
  end

  let(:commands) { %w[abide yolo tell] }

  {
    ['eli', 'on'] => %w[silo eli on],
    ['on', 'eli'] => %w[silo eli on],
    ['silo ⑂ local', 'on'] => ['silo', 'silo', '⑂', 'local', 'on'],
    ['silo', 'local', 'on'] => ['silo', 'silo', '⑂', 'local', 'on'],
    ['benito', 'on'] => %w[silo elita.benito on],
    ['silo', 'elle', 'on'] => ['silo', 'elle', 'on'],
    ['tell', 'bob', 'on'] => ['tell', 'bob', 'on'],
    ['off', 'eli'] => %w[silo eli off],
    ['benito', 'off'] => %w[silo elita.benito off],
    ['silo', 'gecko', 'off'] => ['silo', 'gecko', 'off']
  }.each do |args, expected|
    context "when the args are #{args.join(' ')}" do
      it 'reads them as the name sentence' do
        expect(described_class.rewrite(args, roster, commands)).to eq(expected)
      end
    end
  end

  context 'when one role is more than one dude' do
    it 'aborts' do
      expect { described_class.rewrite(%w[arana on], roster, commands) }
        .to raise_error(SystemExit)
    end
  end

  context 'when no dude has the name' do
    it 'aborts' do
      expect { described_class.rewrite(%w[gecko on], roster, commands) }
        .to raise_error(SystemExit)
    end
  end

  context 'when the first word is a command that is no dude' do
    it 'leaves the args to that command' do
      expect(described_class.rewrite(%w[yolo on], roster, commands))
        .to eq(%w[yolo on])
    end
  end

  context 'when the first word is a command and a dude full name' do
    it 'wakes the dude' do
      roster['abide'] = {}
      expect(described_class.rewrite(%w[abide on], roster, commands))
        .to eq(%w[silo abide on])
    end
  end
end
