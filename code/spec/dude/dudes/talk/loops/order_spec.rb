require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/order'

module Dude
  module Dudes
    describe Talk::Loops::Order do
      let(:text) do
        tag = %(<cross-session-message from="uds:/a" from-name="loops">)
        lead = 'Another Claude session sent a message:'
        body = described_class.delete('a1b2c3')
        "#{lead}\n#{tag}\n#{body}\n</cross-session-message>"
      end

      def from(name) = text.sub('loops', name)

      it { expect(described_class.includes?(text, 'a1b2c3')).to be true }
      it { expect(described_class.includes?(text, 'c0ffee42')).to be false }
      it { expect(described_class.includes?(text, 'a1b2c3d')).to be false }
      it { expect(described_class.includes?(text, '')).to be false }
      it { expect(described_class.includes?(from('x'), 'a1b2c3')).to be false }
    end
  end
end
