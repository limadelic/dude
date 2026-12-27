require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/base'

describe Dude::Local::Recap::Base do
  include RR::DSL

  let(:file) { Object.new }
  let(:session) { 'sid' }
  let(:saved) { [] }
  let(:status) do
    { 'base' => { 'sid' => 10, 'other' => 20 }, 'color' => 'green' }
  end
  let(:kept) { { 'base' => { 'other' => 20 }, 'color' => 'green' } }

  before do
    stub(file).home { '/fig' }
    stub(file).load('/fig') { status }
    stub(file).save { |*call| saved << call }
    described_class.new(session, file).forget
  end

  it 'removes only the base of the session' do
    expect(saved).to eq([['/fig', kept]])
  end

  context 'when the session has no base' do
    let(:session) { 'new' }

    it('writes no status') { expect(saved).to be_empty }
  end

  context 'when the base is the old number form' do
    let(:status) { { 'base' => 10 } }

    it('writes no status') { expect(saved).to be_empty }
  end

  context 'when the status file is missing' do
    let(:status) { {} }

    it('writes no status') { expect(saved).to be_empty }
  end
end
