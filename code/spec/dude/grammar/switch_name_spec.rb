require_relative '../../spec_helper'
require_relative '../../../lib/dude/grammar/switch_name'

describe Dude::Grammar::SwitchName do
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
    allow(Dude::Dudes::Lists::Known).to receive(:new) do
      double(names: roster.keys, pool: roster.keys)
    end
  end

  {
    ['kiwi', 'on'] => %w[@ kiwi on],
    ['on', 'kiwi'] => %w[@ kiwi on],
    ['heron ⑂ pear', 'on'] => ['@', 'heron', '⑂', 'pear', 'on'],
    ['heron', 'pear', 'on'] => ['@', 'heron', '⑂', 'pear', 'on'],
    ['birch', 'on'] => %w[@ lime.birch on],
    ['silo', 'date', 'on'] => ['silo', 'date', 'on'],
    ['tell', 'ash', 'on'] => ['tell', 'ash', 'on'],
    ['off', 'kiwi'] => %w[@ kiwi off],
    ['birch', 'off'] => %w[@ lime.birch off],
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
    ['kiwi', 'rm'] => %w[@ kiwi rm],
    ['rm', 'kiwi'] => %w[@ kiwi rm],
    ['birch', 'rm'] => %w[@ lime.birch rm],
    ['heron', 'pear', 'rm'] => ['@', 'heron', '⑂', 'pear', 'rm'],
    ['birch', 'mv', 'sage'] => %w[@ lime.birch mv sage],
    ['birch', 'mv', 'date', '⑂', 'fog'] =>
      ['@', 'lime.birch', 'mv', 'date', '⑂', 'fog'],
    ['date', 'mv', 'dom', 'fig'] => ['@', 'date', 'mv', 'dom', 'fig'],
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
    ['kiwi', 'color', 'green'] => %w[@ kiwi color green],
    ['color', 'kiwi', 'green'] => %w[@ kiwi color green],
    ['color', 'kiwi'] => %w[@ kiwi color],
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
        .to eq(['@', 'wren.egret', '-rm'])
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
        .to eq(%w[@ abide on])
    end
  end

  context 'when a sentence command is a dude full name' do
    before { roster['eli'] = {} }

    {
      %w[eli color purple] => %w[@ eli color purple],
      %w[eli mv zed] => %w[@ eli mv zed],
      %w[eli rm] => %w[@ eli rm],
      %w[eli on] => %w[@ eli on]
    }.each do |args, expected|
      it "gives #{args.join(' ')} to the dude" do
        expect(described_class.rewrite(args, registry, commands))
          .to eq(expected)
      end
    end
  end

  context 'when a dude named eli is also the lint command' do
    let(:commands) { %w[abide yolo tell eli] }

    before { roster['eli'] = {} }

    ['eli', 'eli local', 'eli global'].each do |args|
      it "leaves #{args} to the lint" do
        expect(described_class.rewrite(args.split, registry, commands))
          .to eq(args.split)
      end
    end
  end

  context 'when the dude eli is removed' do
    let(:removed) { { 'eli' => {} } }
    let(:commands) { %w[abide yolo tell eli] }

    it 'does not take eli -rm as the lint command' do
      at = Dude::Grammar::AtName.new(%w[eli -rm], commands)
      expect(
        Dude::Grammar::OnOffDude.new(registry, [], at)
          .taken?(%w[eli], '-rm', [])
      ).to be(false)
    end
  end

  context 'when a dude is named like a command word' do
    let(:commands) { %w[abide yolo tell loops] }

    before { roster['loops'] = {} }

    it 'wakes the dude on loops on' do
      expect(described_class.rewrite(%w[loops on], registry, commands))
        .to eq(%w[@ loops on])
    end
  end

  def rewrite(args) = described_class.rewrite(args, registry, commands)

  {
    'a bare color is the head' => [%w[color], %w[color]],
    'dom is no name after mv' => [%w[mv dom @-x], %w[mv dom @-x]],
    'a wildcard before mv is no dude' => [%w[* mv dom fig], %w[* mv dom fig]],
    'a bad mark after mv is usage' => [%w[birch mv @-x], %w[usage]],
    'a dom filter with a dude is kept' => [%w[dom @kiwi on], %w[dom @kiwi on]],
    'a dom filter with a bad word is usage' =>
      [%w[dom @kiwi x on], %w[usage]],
    'a marked name with two words is usage' => [%w[@kiwi x on], %w[usage]],
    'a bad marked name is usage' => [%w[@-x on], %w[usage]]
  }.each do |name, (args, expected)|
    it(name) { expect(rewrite(args)).to eq(expected) }
  end

  context 'when a dude is named like a colour' do
    let(:roster) { super().merge('green' => {}) }
    let(:args) { %w[color green] }

    it('keeps color green for the color') { expect(rewrite(args)).to eq(args) }
  end

  context 'when a command word is also a dude name' do
    let(:roster) { super().merge('abide' => {}) }
    let(:args) { %w[abide] }

    it('keeps the abide command') { expect(rewrite(args)).to eq(args) }
  end
end
