require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/park'

module Dude
  module Dudes
    module Sleep
      describe Park, 'of a live dude beside a removed one' do
        let(:sut) { described_class.new('dude', 'x9', parked, seat) }
        let(:parked) { Object.new }
        let(:seat) { Object.new }
        let(:helper) { Object.new }
        let(:finder) { Object.new }
        let(:live) { { 'name' => 'dude', 'sessionId' => 'x9', 'id' => 'j9' } }
        let(:gone) { { 'name' => 'dude1', 'sessionId' => 'd1', 'id' => 'j1' } }

        before do
          stub(Loops).agents { helper }
          stub(helper).rows { [gone, live] }
          stub(Job).find_class { finder }
          stub(finder).session('x9') { nil }
          stub(helper).call
          stub(Scratch).new('j9') { helper }
          stub(helper).park
          mock(parked).save('dude', 'x9', nil, nil, { 'job' => 'j9' }).ordered
          mock(Claude).run('stop', 'j9').ordered
          mock(Claude).run('rm', 'j9').ordered
          mock(seat).call('dude', 'x9', live).ordered
        end

        it('parks, stops and removes the live one') do
          expect(sut.call).to be(true)
        end
      end
    end
  end
end
