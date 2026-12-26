require_relative '../../spec_helper'
require_relative '../../../lib/dude/loops/agents'

describe Dude::Loops::Agents do
  include RR::DSL

  context 'when claude is not on the PATH' do
    before do
      stub(Dude::Launch::Child).capture2('claude', 'agents', '--json') do
        raise Errno::ENOENT, 'claude'
      end
    end

    it 'raises Missing' do
      expect { described_class.new.rows }
        .to raise_error(Dude::Dudes::Claude::Missing)
    end
  end
  context 'when claude prints text that is not a list' do
    before do
      stub(Dude::Launch::Child).capture2(
        'claude', 'agents', '--all', '--json'
      ) do
        ["oops\nmore\n", nil]
      end
    end

    it 'raises Missing with the one line claude printed' do
      expect { described_class.new.rows('--all') }
        .to raise_error(Dude::Dudes::Claude::Missing, 'oops more')
    end
  end

  context 'when claude prints nothing' do
    before do
      stub(Dude::Launch::Child).capture2(
        'claude', 'agents', '--all', '--json'
      ) do
        ['', nil]
      end
    end

    it 'raises Missing that says claude agents failed' do
      expect { described_class.new.rows('--all') }
        .to raise_error(Dude::Dudes::Claude::Missing, 'claude agents failed')
    end
  end

  context 'when a row has no pid' do
    let(:out) { '[{"name":"wren","state":"blocked"},{"name":"tern","pid":7}]' }

    before do
      stub(Dude::Launch::Child).capture2('claude', 'agents', '--json') { [out, nil] }
    end

    it 'leaves the row out of the live rows' do
      expect(described_class.new.rows.map { |row| row['name'] }).to eq(['tern'])
    end

    it 'keeps the row in the rows with --all' do
      stub(Dude::Launch::Child).capture2(
        'claude', 'agents', '--all', '--json'
      ) do
        [out, nil]
      end
      expect(described_class.new.rows('--all').size).to eq(2)
    end
  end
end
