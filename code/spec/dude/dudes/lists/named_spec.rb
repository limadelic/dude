require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/named'

describe Dude::Dudes::Lists::Named do
  include RR::DSL

  let(:selector) { Object.new }
  let(:parentage) { Object.new }
  let(:registry) { Object.new }
  let(:rows) { {} }
  let(:dudes) { [] }
  let(:groups) { [] }

  before do
    stub(Dude::Dudes::Lists::Selector).new { selector }
    stub(registry).parentage { parentage }
    stub(registry).known_rows { rows }
    stub(selector).dudes { dudes }
    stub(selector).groups { groups }
  end

  def refusal = described_class.new([], registry).refuse

  def refuses(name) = raise_error(Dude::Refusal, "failed: #{name} is a fork")

  context 'with a live fork named in full' do
    let(:dudes) { ['oak ⑂ live'] }

    before { stub(parentage).fork?('oak ⑂ live') { true } }

    it('refuses it') { expect { refusal }.to refuses('oak ⑂ live') }
  end

  context 'with a removed fork named in full' do
    let(:dudes) { ['oak ⑂ gone'] }

    before { stub(parentage).fork?('oak ⑂ gone') { true } }

    it('refuses it') { expect { refusal }.to refuses('oak ⑂ gone') }
  end

  context 'with two live forks named in full' do
    let(:dudes) { ['oak ⑂ live', 'oak ⑂ gone'] }

    before do
      stub(parentage).fork?('oak ⑂ live') { true }
      stub(parentage).fork?('oak ⑂ gone') { true }
    end

    it('refuses the first') { expect { refusal }.to refuses('oak ⑂ live') }
  end

  context 'with a fork named by suffix' do
    let(:groups) { ['gone'] }
    let(:rows) { { 'oak ⑂ live' => {}, 'oak ⑂ gone' => {} } }

    before do
      stub(parentage).fork?('oak ⑂ live') { true }
      stub(parentage).fork?('oak ⑂ gone') { true }
      stub(parentage).fork_named?('oak ⑂ live', 'gone') { false }
      stub(parentage).fork_named?('oak ⑂ gone', 'gone') { true }
    end

    it('refuses it') { expect { refusal }.to refuses('oak ⑂ gone') }
  end

  context 'with a plain dude' do
    let(:dudes) { ['oak'] }

    before { stub(parentage).fork?('oak') { false } }

    it('does not refuse it') { expect { refusal }.not_to raise_error }
  end

  context 'with a dom set' do
    let(:rows) { { 'oak ⑂ live' => {} } }

    before { stub(parentage).fork?('oak ⑂ live') { true } }

    it('does not refuse it') { expect { refusal }.not_to raise_error }
  end

  context 'with a type set' do
    it('does not refuse it') { expect { refusal }.not_to raise_error }
  end

  context 'with a glob set' do
    it('does not refuse it') { expect { refusal }.not_to raise_error }
  end
end
