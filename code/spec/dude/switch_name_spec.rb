require_relative '../spec_helper'
require_relative '../../lib/dude/switch_name'

describe Dude::SwitchName do
  let(:roster) do
    {
      'kiwi' => {}, 'heron ⑂ pear' => {}, 'date' => { 'dom' => 'plum' },
      'lime.birch' => {}, 'fig.maple' => {}, 'pear.maple' => {}
    }
  end

  let(:registry) do
    double(
      roster: roster, removed: removed.keys, removed_rows: removed, known: []
    )
  end
  let(:removed) { {} }
  let(:commands) { %w[abide yolo tell] }

  before do
    allow(Dude::Silo::Known).to receive(:new) do
      double(names: roster.keys, pool: roster.keys)
    end
  end

  {
    ['kiwi', 'on'] => %w[silo kiwi on],
    ['on', 'kiwi'] => %w[silo kiwi on],
    ['heron ⑂ pear', 'on'] => ['silo', 'heron', '⑂', 'pear', 'on'],
    ['heron', 'pear', 'on'] => ['silo', 'heron', '⑂', 'pear', 'on'],
    ['birch', 'on'] => %w[silo lime.birch on],
    ['silo', 'date', 'on'] => ['silo', 'date', 'on'],
    ['tell', 'ash', 'on'] => ['tell', 'ash', 'on'],
    ['off', 'kiwi'] => %w[silo kiwi off],
    ['birch', 'off'] => %w[silo lime.birch off],
    ['silo', 'gecko', 'off'] => ['silo', 'gecko', 'off']
  }.each do |args, expected|
    context "when the args are #{args.join(' ')}" do
      it 'reads them as the name sentence' do
        expect(described_class.rewrite(args, registry, commands))
          .to eq(expected)
      end
    end
  end

  {
    ['kiwi', 'rm'] => %w[silo kiwi rm],
    ['rm', 'kiwi'] => %w[silo kiwi rm],
    ['birch', 'rm'] => %w[silo lime.birch rm],
    ['heron', 'pear', 'rm'] => ['silo', 'heron', '⑂', 'pear', 'rm'],
    ['birch', 'mv', 'sage'] => %w[silo lime.birch mv sage],
    ['birch', 'mv', 'date', '⑂', 'fog'] =>
      ['silo', 'lime.birch', 'mv', 'date', '⑂', 'fog'],
    ['date', 'mv', 'dom', 'fig'] => ['silo', 'date', 'mv', 'dom', 'fig'],
    ['rm', '1', '3'] => %w[rm 1 3],
    ['rm', '1'] => %w[rm 1],
    ['mv', 'sage'] => %w[mv sage],
    ['kiwi', 'rm', 'the', 'file'] => %w[kiwi rm the file],
    ['dom', 'plum', 'rm'] => %w[dom plum rm],
    ['nags', 'rm'] => %w[nags rm],
    ['birch', 'mv', 'new', 'name'] => %w[birch mv new name],
    ['birch', 'mv'] => %w[birch mv],
    ['birch', 'mv', 'dom'] => %w[birch mv dom],
    ['birch', 'mv', 'date', 'fog'] => %w[birch mv date fog],
    ['birch', 'mv', 'date', '⑂', 'fog', 'x'] => %w[birch mv date ⑂ fog x],
    ['birch', 'mv', 'dom', 'fig', 'x'] => %w[birch mv dom fig x]
  }.each do |args, expected|
    context "when the args are #{args.join(' ')}" do
      it 'reads them as the name sentence' do
        expect(described_class.rewrite(args, registry, commands))
          .to eq(expected)
      end
    end
  end

  {
    ['kiwi', 'color', 'green'] => %w[silo kiwi color green],
    ['color', 'kiwi', 'green'] => %w[silo kiwi color green],
    ['color', 'kiwi'] => %w[silo kiwi color],
    ['color', 'green'] => %w[color green],
    ['color', 'kiwi', 'x'] => %w[color kiwi x],
    ['kiwi', 'color', 'x'] => %w[kiwi color x],
    ['kiwi', 'color', 'green', 'red'] => %w[kiwi color green red],
    ['color', 'kiwi', 'green', 'red'] => %w[color kiwi green red]
  }.each do |args, expected|
    context "when the color args are #{args.join(' ')}" do
      it 'reads them as the name sentence' do
        expect(described_class.rewrite(args, registry, commands))
          .to eq(expected)
      end
    end
  end

  context 'when -rm names a removed dude' do
    let(:removed) { { 'wren.egret' => {} } }

    it 'finds it among the removed dudes' do
      expect(described_class.rewrite(%w[egret -rm], registry, commands))
        .to eq(['silo', 'wren.egret', '-rm'])
    end

    it 'does not find a kept dude' do
      expect do
        described_class.rewrite(%w[kiwi -rm], registry, commands)
      end.to raise_error(SystemExit)
    end
  end

  context 'when one role is more than one dude' do
    it 'aborts' do
      expect { described_class.rewrite(%w[maple on], registry, commands) }
        .to raise_error(SystemExit)
    end
  end

  context 'when no dude has the name' do
    it 'aborts' do
      expect { described_class.rewrite(%w[gecko on], registry, commands) }
        .to raise_error(SystemExit)
    end
  end

  context 'when the first word is a command that is no dude' do
    it 'leaves the args to that command' do
      expect(described_class.rewrite(%w[yolo on], registry, commands))
        .to eq(%w[yolo on])
    end
  end

  context 'when the first word is a command and a dude full name' do
    it 'wakes the dude' do
      roster['abide'] = {}
      expect(described_class.rewrite(%w[abide on], registry, commands))
        .to eq(%w[silo abide on])
    end
  end
end
