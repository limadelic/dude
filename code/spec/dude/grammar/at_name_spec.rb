require_relative '../../spec_helper'
require_relative '../../../lib/dude/grammar/at_name'
require_relative '../../../lib/dude/dudes/claude'

describe Dude::Grammar::AtName do
  include RR::DSL

  %w[rm off ls yolo].each do |word|
    it "refuses the bare command word #{word} before any claude call" do
      dont_allow(Dude::Dudes::Claude).run(anything, anything)
      expect_refusal("failed: #{word} is a command, use @#{word}\n") do
        described_class.new(['new', word], %w[yolo]).special
      end
    end
  end

  it 'takes minion with @ as minion of the dude' do
    expect(described_class.new(%w[minion @dune.sage], %w[yolo]).head)
      .to eq(%w[minion dune.sage])
  end

  it 'keeps off with @ as it was' do
    expect(described_class.new(%w[off @dune.sage], %w[yolo]).head)
      .to eq(%w[off @dune.sage])
  end

  it 'strips the @ from the name of mv' do
    expect(described_class.new(%w[mv @dune.sage], %w[yolo]).special)
      .to eq(%w[mv dune.sage])
  end

  def run(args) = described_class.new(args, %w[yolo])

  def value
    yield
  rescue Dude::Refusal => error
    error.message
  end

  {
    'bare mv after a name' => [[:special], %w[@dune.sage off mv], %w[usage]],
    'name then mv' => [[:special], %w[@dune.sage mv], nil],
    'mv with no name first' => [[:special], %w[off dune.sage mv], nil],
    'mv, name, new' => [[:special], %w[mv @dune.sage new], nil],
    'name first' => [[:head], %w[@dune.sage off], %w[@ dune.sage off]],
    'lone @ kept' => [[:head], %w[yolo @], %w[yolo @]],
    'dashed name' => [[:head], %w[yolo @dune-sage], %w[usage]],
    'plain word name' => [[:name_of, 'dune-sage'], %w[yolo], 'dune-sage']
  }.each do |name, (meth, args, wanted)|
    it(name) { expect(value { run(args).public_send(*meth) }).to eq(wanted) }
  end

  context 'with the breaks the sweep found' do
    let(:off) { run(%w[off @dune.sage]) }
    let(:lone) { run(%w[@dune.sage]) }
    let(:bad) { run(%w[@dune-sage off]) }
    let(:yolo) { run(%w[yolo]) }
    let(:letter) { run(%w[yolo @a]) }
    let(:inside) { run(%w[yolo dune@sage]) }

    it('leaves off with @ out of mv') { expect(off.special).to be_nil }
    it('splits a lone @name') { expect(lone.head).to eq(%w[@ dune.sage]) }
    it('gives usage for a bad name first') { expect(bad.head).to eq(%w[usage]) }
    it('keeps a lone command word') { expect(yolo.head).to eq(%w[yolo]) }
    it('takes a one letter name') { expect(letter.head).to eq(%w[yolo a]) }
    it('keeps dune@sage') { expect(inside.head).to eq(%w[yolo dune@sage]) }
  end

  context 'with the group and mv breaks the sweep found' do
    let(:at) { described_class.new(%w[yolo], %w[yolo]) }
    let(:mixed) { %w[@dune.sage off] }
    let(:stripped) { %w[dune.sage off] }
    let(:star) { %w[@dune*] }
    let(:one) { %w[@dune.sage] }
    let(:bare) { %w[dune.sage] }

    it('is no plain pair') { expect(at.plain?(%w[off yolo])).to eq(false) }
    it('marks a group with one @') { expect(at.marked?(mixed)).to eq(true) }
    it('strips the @ of each word') { expect(at.strip(mixed)).to eq(stripped) }
    it('keeps the star of @dune*') { expect(at.strip(star)).to eq(star) }
    it('mv_rest drops the @') { expect(at.mv_rest('mv', one)).to eq(bare) }
    it('mv_rest keeps rest') { expect(at.mv_rest('mv', mixed)).to eq(mixed) }
  end

  context 'with the new and mv names the sweep found' do
    let(:lone_new) { run(%w[new]) }
    let(:new_name) { value { run(%w[new @dune.sage]).special } }
    let(:new_bad) { value { run(%w[new @dune-sage]).special } }
    let(:new_rest) { value { run(%w[new @dune.sage solo]).special } }
    let(:mv_bad) { run(%w[mv @dune-sage]) }
    let(:rest_want) { %w[new dune.sage solo] }
    let(:nags) { run(%w[new nags]) }
    let(:dashed) { run(%w[mv -rm]) }

    def named_new(word) = run(['new', word]).special

    it('keeps a lone new') { expect(lone_new.special).to eq(%w[new]) }
    it('takes the name') { expect(new_name).to eq(%w[new dune.sage]) }
    it('usage for a bad name') { expect(new_bad).to eq(%w[usage]) }
    it('keeps words after name') { expect(new_rest).to eq(rest_want) }
    it('usage for a bad mv name') { expect(mv_bad.special).to eq(%w[usage]) }
    %w[solo fork dom color].each do |word|
      it("keeps #{word}") { expect { named_new(word) }.not_to raise_error }
    end
    it('refuses nags') { expect { nags.special }.to raise_error(Dude::Refusal) }
    it('does not refuse -rm') { expect { dashed.special }.not_to raise_error }
  end

  context 'with the head and command breaks the sweep found' do
    let(:shaped) { described_class.new(%w[mv @dune.sage], ['mv NAME']) }
    let(:quoted) { run(['yolo @dune.sage']) }
    let(:after) { run(%w[yolo @dune.sage solo]) }
    let(:mv_dune) { %w[mv dune.sage] }
    let(:yolo_dune) { %w[yolo dune.sage] }
    let(:after_want) { %w[yolo dune.sage solo] }

    it('takes mv NAME') { expect(shaped.head).to eq(mv_dune) }
    it('splits quoted words') { expect(quoted.head).to eq(yolo_dune) }
    it('keeps words after a name') { expect(after.head).to eq(after_want) }
  end
end
