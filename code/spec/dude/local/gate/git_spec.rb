require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/gate/git'

module Dude
  module Local
    module Gate
      describe Git do
        def targets(*args) = described_class.new(args).targets

        let(:args) { ['-c', 'core.x=1', 'checkout', '--', 'walter'] }

        it('takes no target with no args') { expect(targets).to eq([]) }
        it { expect(targets(*args)).to eq(args) }
        let(:plain) { %w[checkout -- walter] }

        it { expect(targets(*plain)).to eq(plain) }
        it { expect(targets('status')).to eq([]) }
        it { expect(targets('-C', 'walter', 'status')).to eq([]) }
        it { expect(targets('--bare', 'status')).to eq([]) }
        it { expect(targets('diff', '--output=x')).to eq(%w[x]) }
        let(:tagged) { %w[tag a --output=x] }

        it { expect(targets(*tagged)).to eq(tagged) }
      end
    end
  end
end
