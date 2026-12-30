require 'dude/interface/help/forms'

module Dude
  module Interface
    module Help
      describe Forms do
        let(:fork) { described_class.lines('fork', 'fork NAME', 'LINE') }
        let(:ls) { described_class.lines('ls', 'ls', 'LINE') }
        let(:columns) { fork.map { _1.index('#') }.uniq }

        it('keeps the line first') { expect(fork.first).to end_with('# LINE') }
        it('gives a line for each form') { expect(fork.size).to eq 7 }
        it('puts the # in one column') { expect(columns.size).to eq 1 }
        it('has no forms for ls') { expect(ls).to eq ['dude ls  # LINE'] }
      end
    end
  end
end
