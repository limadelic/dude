require_relative '../../spec_helper'
require 'dude/launch/exit_code'

module Dude
  module Launch
    describe ExitCode do
      let(:status) { Object.new }
      let(:code) { described_class.of(status) }

      before do
        stub(status).signaled? { killed }
        stub(status).termsig { 15 }
        stub(status).exitstatus { 3 }
      end

      context 'when the program ends' do
        let(:killed) { false }

        it('is its status') { expect(code).to eq 3 }
      end

      context 'when the program is killed' do
        let(:killed) { true }

        it('is 128 plus the signal') { expect(code).to eq 143 }
      end
    end
  end
end
