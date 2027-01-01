require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/interval'

module Dude
  module Dudes
    describe Talk::Loops::Interval do
      it { expect(described_class.rest?('every 5 minutes')).to be true }
      it { expect(described_class.rest?('cada 2 horas')).to be true }
      it { expect(described_class.rest?('15 mins')).to be true }
      it { expect(described_class.rest?('rake the sand')).to be false }
    end
  end
end
