require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/message'

describe Dude::Dudes::Message do
  include RR::DSL

  let(:sut) { described_class.new('wren', text) }
  let(:text) { 'run CronDelete with id c0ffee42' }
  let(:command) { ['zsh', '-ic', 'azor "$1" "$2"', 'azor', 'wren', text] }
  let(:ok) { true }
  let(:status) { Object.new }
  let(:out) { "sent\n" }

  before do
    stub(status).success? { ok }
    stub(Open3).capture2e(*command) { [out, status] }
  end

  describe 'call' do
    it 'sends the text to the silo through azor' do
      mock(Open3).capture2e(*command) { [out, status] }
      sut.call
    end

    context 'when azor exits 0 after noise on its output' do
      let(:out) { "warning: slow\nsent\n" }

      it 'raises nothing' do
        expect { sut.call }.not_to raise_error
      end
    end

    context 'when azor fails' do
      let(:ok) { false }
      let(:out) { "starting\nno answer from wren\n" }

      it 'raises the last line that azor printed' do
        expect { sut.call }
          .to raise_error(Dude::Dudes::Claude::Failed, 'no answer from wren')
      end
    end

    context 'when the failed line has a non-ASCII character' do
      let(:ok) { false }
      let(:out) { "starting\nfull ⑂\n".force_encoding('US-ASCII') }

      it 'raises the line as UTF-8' do
        expect { sut.call }
          .to raise_error(Dude::Dudes::Claude::Failed, 'full ⑂')
      end
    end
  end
end
