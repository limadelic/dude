require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/park'

describe Dude::Dudes::Sleep::Park, 'of a live dude beside a removed one' do
  include RR::DSL

  let(:sut) { described_class.new('dude', 'x9') }
  let(:parked) { Object.new }
  let(:seat) { Object.new }
  let(:helper) { Object.new }
  let(:live) { { 'name' => 'dude', 'sessionId' => 'x9', 'id' => 'j9' } }
  let(:gone) { { 'name' => 'dude1', 'sessionId' => 'd1', 'id' => 'j1' } }

  before do
    stub(Dude::Loops::Agents).new { helper }
    stub(Dude::Dudes::Sleep::Parked).new.with_no_args { parked }
    stub(Dude::Dudes::Sleep::Seat).new.with_no_args { seat }
    stub(helper).rows { [gone, live] }
    stub(Dude::Job::Find).new(anything, 'x9') { helper }
    stub(helper).call
    stub(Dude::Dudes::Sleep::Scratch).new('j9') { helper }
    stub(helper).park
    mock(parked).save('dude', 'x9', nil, nil, { 'job' => 'j9' }).ordered
    mock(Dude::Dudes::Claude).run('stop', 'j9').ordered
    mock(Dude::Dudes::Claude).run('rm', 'j9').ordered
    mock(seat).call('dude', 'x9', live).ordered
  end

  it('parks, stops and removes the live one') { expect(sut.call).to be(true) }
end
