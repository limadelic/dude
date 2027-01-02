require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/gate/quotes'

module Dude
  module Local
    module Gate
      describe Quotes do
        describe '.uncomment' do
          it { expect(described_class.uncomment('echo a # b')).to eq 'echo a ' }
        end

        describe '.unquote' do
          it { expect(described_class.unquote("'a b'")).to eq 'a b' }
        end
      end
    end
  end
end
