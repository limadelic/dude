require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/exact'

describe Dude::Silo::Exact do
  let(:sut) { described_class.new(roster) }
  let(:roster) do
    {
      'rec.kent' => { 'dom' => 'rec', 'type' => 'idol' },
      'rec.kent ⑂ sprig' => { 'dom' => 'rec', 'parent' => 'rec.kent' },
      'oak' => { 'dom' => 'oak', 'type' => 'core' }
    }
  end

  describe '#verify!' do
    it 'passes an idol by its full name' do
      expect { sut.verify!('idol', 'rec.kent') }.not_to raise_error
    end

    it 'passes an idol by its role' do
      expect { sut.verify!('idol', 'kent') }.not_to raise_error
    end

    it 'aborts an unknown idol name' do
      expect { sut.verify!('idol', 'gecko') }
        .to raise_error(SystemExit, 'no idol named gecko')
    end

    it 'aborts a partial role' do
      expect { sut.verify!('idol', 'ken') }
        .to raise_error(SystemExit, 'no idol named ken')
    end

    it 'aborts a name that is only a fork' do
      expect { sut.verify!('idol', 'sprig') }
        .to raise_error(SystemExit, 'no idol named sprig')
    end

    it 'aborts an idol name given for another type' do
      expect { sut.verify!('core', 'rec.kent') }
        .to raise_error(SystemExit, 'no core named rec.kent')
    end
  end
end
