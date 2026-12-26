require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/exact'

describe Dude::Dudes::Lists::Exact do
  let(:sut) { described_class.new(roster, names) }
  let(:roster) do
    {
      'rec.kent' => { 'dom' => 'rec', 'type' => 'idol' },
      'rec.kent ⑂ sprig' => {
        'dom' => 'rec', 'parent' => 'rec.kent', 'fork' => 'sprig'
      },
      'oak' => { 'dom' => 'oak', 'type' => 'core' },
      'oak ⑂ sprout' => {
        'dom' => 'oak', 'parent' => 'oak', 'fork' => 'sprout'
      },
      'fern' => { 'dom' => 'moss', 'type' => 'solo' }
    }
  end
  let(:names) { roster.keys + ['oak ⑂ bloom'] }

  describe '#verify!' do
    it 'passes an idol by its full name' do
      expect { sut.verify!('idol', 'rec.kent') }.not_to raise_error
    end

    it 'passes an idol by its role' do
      expect { sut.verify!('idol', 'kent') }.not_to raise_error
    end

    it 'aborts an unknown idol name' do
      expect { sut.verify!('idol', 'gecko') }
        .to raise_error(SystemExit, 'failed: no idol named gecko')
    end

    it 'aborts a partial role' do
      expect { sut.verify!('idol', 'ken') }
        .to raise_error(SystemExit, 'failed: no idol named ken')
    end

    it 'aborts a name that is only a fork' do
      expect { sut.verify!('idol', 'sprig') }
        .to raise_error(SystemExit, 'failed: no idol named sprig')
    end

    it 'aborts an idol name given for another type' do
      expect { sut.verify!('core', 'rec.kent') }
        .to raise_error(SystemExit, 'failed: no core named rec.kent')
    end

    it 'passes a core by its exact name' do
      expect { sut.verify!('core', 'oak') }.not_to raise_error
    end

    it 'aborts a core given by a role' do
      expect { sut.verify!('core', 'kent') }
        .to raise_error(SystemExit, 'failed: no core named kent')
    end

    it 'aborts a solo given as a core' do
      expect { sut.verify!('core', 'fern') }
        .to raise_error(SystemExit, 'failed: no core named fern')
    end

    it 'passes a solo by its exact name' do
      expect { sut.verify!('solo', 'fern') }.not_to raise_error
    end

    it 'aborts an unknown solo name' do
      expect { sut.verify!('solo', 'gecko') }
        .to raise_error(SystemExit, 'failed: no solo named gecko')
    end

    it 'passes a fork by its full name' do
      expect { sut.verify!('fork', 'oak ⑂ sprout') }.not_to raise_error
    end

    it 'aborts a live fork with no row by its full name' do
      expect { sut.verify!('fork', 'oak ⑂ bloom') }
        .to raise_error(SystemExit, 'failed: no fork named oak ⑂ bloom')
    end

    it 'passes a fork by its suffix' do
      expect { sut.verify!('fork', 'sprig') }.not_to raise_error
    end

    it 'aborts a live fork with no row by its suffix' do
      expect { sut.verify!('fork', 'bloom') }
        .to raise_error(SystemExit, 'failed: no fork named bloom')
    end

    it 'aborts a suffix that is only a dude name' do
      expect { sut.verify!('fork', 'moss') }
        .to raise_error(SystemExit, 'failed: no fork named moss')
    end

    it 'aborts a fork given by its parent' do
      expect { sut.verify!('fork', 'oak') }
        .to raise_error(SystemExit, 'failed: no fork named oak')
    end

    it 'aborts an unknown fork name' do
      expect { sut.verify!('fork', 'gecko') }
        .to raise_error(SystemExit, 'failed: no fork named gecko')
    end
  end
end
