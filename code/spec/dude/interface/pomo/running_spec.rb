require_relative '../../../spec_helper'
require 'dude/interface/pomo/running'

module Dude
  module Interface
    module Pomo
      describe Running do
        let(:state) { Object.new }
        let(:pid) { 123 }
        let(:ps_out) { "123 123 dude pomo timer\n" }
        let(:status) { Object.new }
        let(:sut) { described_class.new(state: state) }

        before do
          stub(state).locked_pid { pid }
          stub(Shell).capture2 { [ps_out, status] }
          stub(Shell).group { 500 }
        end

        [
          [
            'a timer that leads its own group', 500,
            '123 123 dude pomo timer', -123
          ],
          ['a timer in another group', 500, '123 456 dude pomo timer', 123],
          ['a timer in our own group', 123, '123 123 dude pomo timer', 123],
          ['a timer.sh in another group', 500, '123 456 sh timer.sh', 123],
          ['a dead pid', 500, '', nil],
          ['another program', 500, '123 123 sleep 600', nil],
          ['pid 1', 500, '1 1 dude pomo timer', nil],
          ['pid 0', 500, '0 0 dude pomo timer', nil]
        ].each do |name, own, line, want|
          context "for #{name}" do
            before { stub(Shell).group { own } }

            it("gives #{want.inspect}") { expect(sut.target(line)).to eq want }
          end
        end

        context 'with the target of the lock alive' do
          before { mock(Shell).stop(-123) }

          it('sends TERM to the target of the lock') { sut.stop }
        end

        context 'with no process in the read of ps' do
          let(:ps_out) { '' }

          before { dont_allow(Shell).stop }

          it('gives nil when ps finds none') { expect(sut.stop).to be_nil }
        end

        [nil, 1, -5].each do |no_pid|
          context "with #{no_pid.inspect} in the lock" do
            let(:pid) { no_pid }

            before { dont_allow(Shell).capture2 }

            it('asks nothing') { sut.stop }
          end
        end
      end
    end
  end
end
