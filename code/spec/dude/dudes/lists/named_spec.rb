require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/named'
describe Dude::Dudes::Lists::Named do
  include RR::DSL

  let(:registry) { Object.new }
  let(:parentage) { Object.new }
  let(:rows) { {} }
  let(:terms) { [] }

  before do
    stub(registry).known_rows { rows }
    stub(registry).parentage { parentage }
  end

  def term(kind, name = nil)
    Object.new.tap do |term|
      stub(term).kind { kind }
      stub(term).name { name }
      stub(term).minus? { false }
    end
  end

  def refusal = described_class.new(terms, registry).refuse

  def refuses(name) = raise_error(Dude::Refusal, "failed: #{name} is a fork")

  context 'with a live fork named in full' do
    let(:terms) { [term('@', 'oak ⑂ live')] }

    before { stub(parentage).fork?('oak ⑂ live') { true } }

    it('refuses a live fork') { expect { refusal }.to refuses('oak ⑂ live') }
  end

  context 'with a removed fork named in full' do
    let(:terms) { [term('@', 'oak ⑂ gone')] }

    before { stub(parentage).fork?('oak ⑂ gone') { true } }

    it('refuses a gone fork') { expect { refusal }.to refuses('oak ⑂ gone') }
  end

  context 'with two forks named in full' do
    let(:terms) { [term('@', 'oak ⑂ live'), term('@', 'oak ⑂ gone')] }

    before do
      stub(parentage).fork?('oak ⑂ live') { true }
      stub(parentage).fork?('oak ⑂ gone') { true }
    end

    it('refuses the first') { expect { refusal }.to refuses('oak ⑂ live') }
  end

  context 'with a fork named by suffix' do
    let(:terms) { [term('fork', 'gone')] }
    let(:rows) { { 'oak ⑂ live' => {}, 'oak ⑂ gone' => {} } }

    before do
      stub(parentage).fork?('oak ⑂ gone') { true }
      stub(parentage).fork_named?('oak ⑂ live', 'gone') { false }
      stub(parentage).fork_named?('oak ⑂ gone', 'gone') { true }
    end

    it('refuses by suffix') { expect { refusal }.to refuses('oak ⑂ gone') }
  end

  context 'with a plain dude' do
    let(:terms) { [term('@', 'oak')] }

    before { stub(parentage).fork?('oak') { false } }

    it('does not refuse a plain dude') { expect(refusal).to eq nil }
  end

  context 'with a dom set' do
    let(:terms) { [term('dom', 'plum')] }
    let(:rows) { { 'oak' => {}, 'oak ⑂ gone' => {} } }

    before do
      stub(parentage).dom('oak') { 'plum' }
      stub(parentage).dom('oak ⑂ gone') { 'plum' }
      stub(parentage).fork?('oak') { false }
      stub(parentage).fork?('oak ⑂ gone') { true }
    end

    it('does not refuse a dom filter') { expect(refusal).to eq nil }
  end

  context 'with a type set' do
    let(:terms) { [term('cores')] }
    let(:rows) { { 'oak' => {}, 'oak ⑂ live' => {} } }

    before do
      stub(parentage).kind('oak') { 'core' }
      stub(parentage).kind('oak ⑂ live') { 'core' }
      stub(parentage).fork?('oak') { false }
      stub(parentage).fork?('oak ⑂ live') { true }
    end

    it('does not refuse a type filter') { expect(refusal).to eq nil }
  end

  context 'with a glob set' do
    let(:terms) { [term('oak*')] }
    let(:rows) { { 'oak' => {}, 'oak ⑂ live' => {} } }

    before do
      stub(parentage).fork?('oak') { false }
      stub(parentage).fork?('oak ⑂ live') { true }
    end

    it('does not refuse a glob filter') { expect(refusal).to eq nil }
  end
end
